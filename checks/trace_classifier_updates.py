"""Trace the first training examples under the two recovered classifier versions.

Usage: python3 trace_classifier_updates.py "/path/to/ALL LIVNIUM" [--json trace.json]
This runs the original first-pass code on a seed-42 shuffled prefix. Early stopping
changes no update in that prefix. Each state snapshot excludes timestamps and UUIDs.
"""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import random
import sys
from tempfile import TemporaryDirectory
from types import ModuleType

SESSION = '6dc6bf80-1bc4-4d1c-8f1a-a417a9ac04db.jsonl.reset.2026-03-10T13-08-49.349Z'
LABELS = ('entailment', 'neutral', 'contradiction')


def module_from_text(name, src):
    module = ModuleType(name)
    sys.modules[name] = module
    exec(compile(src, name, 'exec'), module.__dict__)
    return module


def load_code(root, historical):
    source = root / 'test'
    if historical:
        session = root / 'openclaw-conversations-2026-09-02/raw/agents/main/sessions' / SESSION
        records = session.read_text().splitlines()
        def recovered(line):
            message = json.loads(records[line - 1])['message']
            assert message['toolName'] == 'read' and not message['isError']
            return message['content'][0]['text']
        experiment, store_src, field_src = (recovered(i) for i in (23, 25, 27))
    else:
        experiment, store_src, field_src = ((source / name).read_text() for name in
                                            ('experiment_snli.py', 'nova_basin_store.py', 'demo_karma.py'))
    assert store_src == (source / 'nova_basin_store.py').read_text()
    field = module_from_text('demo_karma', field_src)
    store = module_from_text('nova_basin_store', store_src)
    before_loop, marker, _ = experiment.partition('\nDATA_DIR     =')
    assert marker
    exp = module_from_text('snli_trace', before_loop)
    return exp, field.KarmicBasinField, store.NovaBasinStore


class PrefixOrder(random.Random):
    def __init__(self, length):
        super().__init__(42)
        self.length = length

    def shuffle(self, order):
        super().shuffle(order)
        del order[self.length:]


def snapshot(field, store):
    by_label = {}
    for label in LABELS:
        rows = []
        for a in field.anchors.get(label, []):
            aid = store._anchor_to_id[id(a)]
            rows.append(dict(center=a.center, count=a.count, authority=field.authority_of(a),
                             bad_karma=field.bad_karma_of(a), support=store._support_count[aid],
                             harms=store._harm_count.get(aid, 0), status=store._status[aid]))
        by_label[label] = rows
    return by_label


def trace(root, examples, indices, historical):
    exp, field_type, store_type = load_code(root, historical)
    events = []
    with TemporaryDirectory() as tmp:
        field = field_type(rng=random.Random(42), spawn_distance=.30, decay_eta=.08,
                           max_decay_budget=.10)
        store = store_type(field, store_path=str(Path(tmp) / 'state.json'))
        encode, predict = exp.encode_pair, exp.predict_mode

        def encode_checked(premise, hypothesis, cheat_label=None):
            if events:
                events[-1]['state'] = snapshot(field, store)
            i = indices[len(events)]
            assert (premise, hypothesis) == examples[i][:2] and cheat_label is None
            feat = encode(premise, hypothesis)
            events.append(dict(index=i, premise=premise, hypothesis=hypothesis, gold=examples[i][2],
                               feature_digest=sha256(repr(feat).encode()).hexdigest(), ops=[]))
            return feat

        def predict_checked(feat, s, mode):
            pred = predict(feat, s, mode)
            scores = []
            for label in LABELS:
                others = [x for x in LABELS if x != label]
                terms = [s.score(feat, label_good=label, label_bad=x, mode=mode) for x in others]
                scores.append(terms[0][0] if historical else (terms[0][2] + terms[1][2]) / 2)
            assert pred == LABELS[max(range(len(scores)), key=scores.__getitem__)]
            events[-1].update(pred=pred, scores=scores)
            return pred

        def log_op(name):
            original = getattr(store, name)
            def observed(feat, label, **kwargs):
                events[-1]['ops'].append([name, label])
                return original(feat, label, **kwargs)
            return observed

        exp.encode_pair, exp.predict_mode = encode_checked, predict_checked
        store.reinforce, store.decay = log_op('reinforce'), log_op('decay')
        tick = field.tick

        def before_final_tick():
            events[-1]['state'] = snapshot(field, store)
            tick()

        field.tick = before_final_tick
        exp.train_pass(examples, field, store, PrefixOrder(len(indices)), 'karmic',
                       cheat=False, reward_scale=1.0, decay_harm=.30, decay_policy='mistake_only')
    return events


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    parser.add_argument('--json', type=Path)
    parser.add_argument('--samples', type=int, default=100)
    args = parser.parse_args()
    if not 1 <= args.samples <= 6000:
        parser.error('samples must be in [1, 6000]')
    root = args.archive.resolve()
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(root / 'test'))
    os.environ['SNLI_EMBED_BACKEND'] = 'semantic'
    path = root / 'LIVNIUM/DATABANK/by-original-location/test/data/snli_1.0_train.jsonl'
    exp, _, _ = load_code(root, True)
    rows = exp.load_snli(str(path), 2000, 42)
    order = list(range(len(rows)))
    random.Random(42).shuffle(order)
    order = order[:args.samples]
    hist = trace(root, rows, order, True)
    cur = trace(root, rows, order, False)
    assert all(h['feature_digest'] == c['feature_digest'] for h,c in zip(hist,cur))
    first = {}
    for field in ('scores', 'state', 'pred', 'ops'):
        first[field] = next((i for i,(h,c) in enumerate(zip(hist,cur),1) if h[field] != c[field]),None)
    wanted = {rows[order[i-1]] for i in first.values() if i}
    ids = {}
    with path.open() as f:
        for i, line in enumerate(f,1):
            r = json.loads(line)
            key = (r['sentence1'],r['sentence2'],r['gold_label'])
            if key in wanted:
                ids.setdefault(key,[]).append([i,r['pairID']])
    prefix = [{k: h[k] for k in ('gold','index')} |
              {'historical_pred': h['pred'], 'current_pred': c['pred'],
               'historical_ops': h['ops'], 'current_ops': c['ops']}
              for h,c in zip(hist[:5],cur[:5])]
    if args.samples >= 5:
        assert first == {'scores': 2, 'state': 1, 'pred': 5, 'ops': 1}
        expected = [(4162,0,0,0,True,False), (5457,1,0,0,True,True), (5178,1,1,1,True,False),
                    (5737,1,1,1,True,False), (437,1,0,1,True,False)]
        observed = [(r['index'], LABELS.index(r['gold']), LABELS.index(r['historical_pred']),
                     LABELS.index(r['current_pred']), any(op == 'reinforce' for op,_ in r['historical_ops']),
                     any(op == 'reinforce' for op,_ in r['current_ops'])) for r in prefix]
        assert observed == expected
        first_old = hist[0]['state']['entailment']
        assert hist[0]['scores'] == cur[0]['scores'] == [0, 0, 0]
        assert len(first_old) == 1 and first_old[0]['authority'] == .08
        assert all(not anchors for anchors in cur[0]['state'].values())
    output = dict(first=first,prefix=prefix,examples=[])
    for turn in sorted({i for i in first.values() if i}):
        h,c = hist[turn-1],cur[turn-1]
        output['examples'].append(dict(turn=turn, source=ids[rows[order[turn-1]]],
                                         historical=h, current=c))
    if args.json:
        args.json.write_text(json.dumps(output,indent=2))
    print('First differences, 1-based training position:',first)
    for row in output['examples']:
        print(row['turn'], row['source'], row['historical']['gold'], row['historical']['pred'],
              row['current']['pred'],row['historical']['ops'],row['current']['ops'])


if __name__ == '__main__':
    main()
