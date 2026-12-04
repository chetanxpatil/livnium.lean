"""Replay one of the eight controlled March classifier configurations.

Usage: python3 checks/replay_classifier_history.py ARCHIVE OUT_DIR OLD_OR_NEW
The third argument has three letters, each h (historical) or c (current), for
scorer, reinforcement policy, and decay implementation, respectively.
"""
import argparse
from collections import Counter
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import random
import sys
from tempfile import TemporaryDirectory
from types import ModuleType

SESSION = '6dc6bf80-1bc4-4d1c-8f1a-a417a9ac04db.jsonl.reset.2026-03-10T13-08-49.349Z'
CAPTURES = {'experiment_snli.py': '28b6ce52', 'demo_karma.py': '3de6983f',
            'nova_basin_store.py': '2f8f23e2'}
DIGESTS = {
    'h': {'experiment_snli.py': '2459d0e0eaf7658cd6f7eebf278731ba09055a0e67f51124ccd1dd47131d6c59',
          'demo_karma.py': 'd16d5a0f3220e7f5be0740b06d9929b5aee53d8bf6c195a3141999da2700411a'},
    'c': {'experiment_snli.py': '245758d1bc634ff0f4d24d58dbaa112ef5227d517d5529bdbd3b95eb0ed71f27',
          'demo_karma.py': 'eb0d238cd154fc06a07853c231bf8af682b1483bb0e6d8de2f7c08ce1eca8e8d'},
}
STORE_DIGEST = '07c535c5e81b9895e59c905120e0f292b2459a8b66c78524afa601efdb2e7d11'
BASINS_DIGEST = '42915ae463ca2babdd76b97d575d2a929a4683ceeac19256790a881ebfdd1b99'

def digest(blob):
    return hashlib.sha256(blob).hexdigest()

def classifier_sources(root):
    session = root/'openclaw-conversations-2026-09-02/raw/agents/main/sessions'/SESSION
    with session.open() as file:
        records = {record.get('id'): record for record in map(json.loads, file)}
    hist = {name: records[key]['message']['content'][0]['text'].encode()
            for name,key in CAPTURES.items()}
    current = {name: (root/'test'/name).read_bytes() for name in CAPTURES}
    for key, sources in [('h', hist), ('c', current)]:
        for name, expected in {**DIGESTS[key], 'nova_basin_store.py': STORE_DIGEST}.items():
            if digest(sources[name]) != expected:
                raise ValueError(f'{key} {name}: source digest differs')
    if digest((root/'test/livnium/basins.py').read_bytes()) != BASINS_DIGEST:
        raise ValueError('base field source digest differs')
    return {'h':hist, 'c':current}

def archived_functions(source, tag):
    prefix, marker, _ = source.decode().partition('\nDATA_DIR     =')
    if not marker:
        raise ValueError('experiment functions not found')
    mod = ModuleType('experiment_'+tag)
    exec(compile(prefix, tag+'/experiment_snli.py', 'exec'), mod.__dict__)
    return mod

def eval_rows(path, labels):
    by_label = {label: [] for label in labels}
    with path.open() as file:
        for line_no, item in enumerate(map(json.loads, file), 1):
            if item['gold_label'] in by_label:
                by_label[item['gold_label']].append((line_no,item))
    sampler = random.Random(99)
    selected = []
    for label in labels:
        sampler.shuffle(by_label[label])
        selected.extend(by_label[label][:500])
    random.Random(99).shuffle(selected)
    return selected

def run(root, out, choice, temp):
    sources = classifier_sources(root)
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(root/'test'))
    os.environ['SNLI_EMBED_BACKEND'] = 'semantic'
    for name in ['demo_karma', 'nova_basin_store']:
        path = temp/(name+'.py')
        path.write_bytes(sources[choice[2]][path.name])
        spec = importlib.util.spec_from_file_location(name, path)
        module = importlib.util.module_from_spec(spec)
        sys.modules[name] = module
        spec.loader.exec_module(module)
    mods = {tag: archived_functions(source['experiment_snli.py'],tag) for tag,source in sources.items()}
    # Keep both original prediction functions before connecting the selected
    # scorer to the original training function's global name.
    scoring = {tag: mod.predict_mode for tag,mod in mods.items()}
    trainer = mods[choice[1]]
    trainer.predict_mode = scoring[choice[0]]
    labels = trainer.LABELS
    data = root/'LIVNIUM/DATABANK/by-original-location/test/data'
    train = trainer.load_snli(str(data/'snli_1.0_train.jsonl'), 2000, 42)
    dev = trainer.load_snli(str(data/'snli_1.0_dev.jsonl'), 500, 99)
    selected = eval_rows(data/'snli_1.0_dev.jsonl', labels)
    if [(item['sentence1'],item['sentence2'],item['gold_label']) for _,item in selected] != dev:
        raise ValueError('development identities and order differ from archived loader')
    gold = [labels.index(label) for _,_,label in dev]
    rng = random.Random(42)
    field = trainer.KarmicBasinField(rng=random.Random(42), spawn_distance=.30,
                                     decay_eta=.08, max_decay_budget=.10)
    store = trainer.NovaBasinStore(field, store_path=str(temp/'basin.json'))
    passes = []
    for n, (reward, harm) in enumerate([(1.,.30),(.35,0.),(.15,0.)],1):
        trainer.train_pass(train,field,store,rng,mode='karmic',cheat=False,
                           reward_scale=reward,decay_harm=harm,decay_policy='mistake_only' if harm else 'none')
        store.save()
        pred = {tag: [labels.index(predict(trainer.encode_pair(a,b),store,'karmic')) for a,b,_ in dev]
                for tag,predict in scoring.items()}
        official = trainer.evaluate(dev,store,'karmic')
        recount = sum(a==b for a,b in zip(gold,pred[choice[0]]))
        if official['correct'] != recount:
            raise ValueError('native evaluation differs from row replay')
        passes.append({'h':pred['h'], 'c':pred['c'], 'matrix':official['confusion'],
                       'correct':recount,'status':dict(Counter(store._status.values()))})
        print(choice, 'pass', n, recount, passes[-1]['status'],flush=True)
    out.mkdir(exist_ok=True,parents=True)
    output = {'labels':labels, 'ids':[item['pairID'] for _,item in selected],
              'source_lines':[line for line,_ in selected], 'gold':gold, 'passes':passes}
    (out/(choice+'.json')).write_text(json.dumps(output))

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('archive',type=Path)
    p.add_argument('out',type=Path)
    p.add_argument('variant',choices=[a+b+c for a in 'hc' for b in 'hc' for c in 'hc'])
    args=p.parse_args()
    with TemporaryDirectory() as temp:
        run(args.archive.resolve(),args.out.resolve(),args.variant,Path(temp))

if __name__=='__main__':
    main()
