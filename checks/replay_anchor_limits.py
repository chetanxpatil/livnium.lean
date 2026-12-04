"""Run a matched anchor experiment from the archived classifier, without its top-level runner.

Arguments: archive root, optional per-class sample sizes and named comparison arm.
Each arm starts empty. The named arms select a threshold, count cap or schedule.
"""
import argparse
import json
import os
from pathlib import Path
import random
import sys
from tempfile import TemporaryDirectory
from types import ModuleType

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    parser.add_argument('--train-per-label', type=int, default=100)
    parser.add_argument('--eval-per-label', type=int, default=100)
    arms = {'baseline': (.30,8), 'near': (.15,8), 'nearest': (.10,8),
            'expanded': (.15,16), 'annealing': (.30,8), 'combined': (.15,16)}
    parser.add_argument('--arm', choices=list(arms))
    parser.add_argument('--light-model', type=Path, help='use this local MiniLM snapshot instead of semantic features')
    parser.add_argument('--mode', choices=['karmic','naive_both','naive_pull'], default='karmic')
    parser.add_argument('--export-dir', type=Path, help='save final per-row labels and evaluate the fixed model on all valid test pairs')
    args = parser.parse_args()
    if args.arm == 'combined' and not args.light_model:
        parser.error('the combined arm requires --light-model')
    root = args.archive.resolve()
    source = root / 'test'
    data = root / 'LIVNIUM/DATABANK/by-original-location/test/data'
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(source))
    os.environ['SNLI_EMBED_BACKEND'] = 'light' if args.light_model else 'semantic'
    if args.light_model:
        os.environ['HF_HUB_OFFLINE'] = '1'
        os.environ['SNLI_LIGHT_MODEL'] = str(args.light_model.resolve())
        os.environ['SNLI_LIGHT_PROJ_DIM'] = '64'
    from demo_karma import KarmicBasinField
    from nova_basin_store import NovaBasinStore
    module = ModuleType('archived_anchor_experiment')
    path = source / 'experiment_snli.py'
    prefix = path.read_text().split('\nDATA_DIR     =', 1)
    if len(prefix) != 2:
        raise ValueError('could not isolate archived functions from top-level training')
    exec(compile(prefix[0], str(path), 'exec'), module.__dict__)
    train = module.load_snli(str(data/'snli_1.0_train.jsonl'), args.train_per_label, 42)
    dev = module.load_snli(str(data/'snli_1.0_dev.jsonl'), args.eval_per_label, 99)
    if args.light_model and not module.prepare_light_embedding_cache(train + dev):
        raise RuntimeError('could not load the specified local MiniLM weights')
    print(f'backend={module.ACTIVE_EMBED_BACKEND} mode={args.mode}', flush=True)
    for arm in ([args.arm] if args.arm else [k for k in arms if k != 'combined']):
        threshold, cap = arms[arm]
        with TemporaryDirectory() as temp:
            field = KarmicBasinField(rng=random.Random(42), spawn_distance=threshold,
                                      max_anchors_per_label=cap, decay_eta=.08, max_decay_budget=.10)
            store = NovaBasinStore(field, store_path=str(Path(temp)/'basins.json'))
            order = random.Random(42)
            rewards, decay = ([1,1,1],[.20,.10,.05]) if arm in ('annealing', 'combined') else ([1,.35,.15],[.30,0,0])
            for n, (reward, harm) in enumerate(zip(rewards, decay), 1):
                module.train_pass(train, field, store, order, mode=args.mode, reward_scale=reward,
                                  decay_harm=harm, decay_policy='mistake_only' if harm else 'none')
                store.save()
                score = module.evaluate(dev, store, args.mode)
                sizes = [len(field.anchors.get(label,[])) for label in module.LABELS]
                print(f'arm={arm} threshold={threshold:.2f} cap={cap} pass={n} anchors={sizes} correct={score["correct"]}/{score["total"]}', flush=True)
            if args.export_dir:
                args.export_dir.mkdir(exist_ok=True,parents=True)
                holdout = module.load_snli(str(data/'snli_1.0_test.jsonl'),None,99)
                if args.light_model and not module.prepare_light_embedding_cache(holdout):
                    raise RuntimeError('could not prepare held-out embeddings')
                for split, rows in [('dev', dev), ('test', holdout)]:
                    gold, pred = [], []
                    for premise, hyp, target in rows:
                        features = module.encode_pair(premise, hyp)
                        pred.append(module.LABELS.index(module.predict_mode(features, store, args.mode)))
                        gold.append(module.LABELS.index(target))
                    total = sum(a == b for a,b in zip(gold,pred))
                    if split == 'dev' and total != score['correct']:
                        raise ValueError('recount differs from the last development pass')
                    tag = f'{arm}-{module.ACTIVE_EMBED_BACKEND}-{args.mode}-{split}'
                    (args.export_dir/(tag+'.json')).write_text(json.dumps({'gold':gold,'pred':pred}))
                    print(f'{tag}: {total}/{len(rows)}',flush=True)

if __name__ == '__main__':
    main()
