"""Replay archived Rung 2 classifiers and saved Rung 3 weights from ALL LIVNIUM.

Usage: python3 checks/replay_rungs.py ARCHIVE OUTPUT PHASE
PHASE is phased, standalone, or neural. Work products go under OUTPUT.
Uses the archived 100-dimensional vectors. No new pretrained model is needed.
"""
import argparse
import json
from pathlib import Path
import sys
import numpy as np

sys.dont_write_bytecode = True
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('archive', type=Path)
parser.add_argument('output', type=Path)
parser.add_argument('phase', choices=['phased', 'standalone', 'neural'])
args = parser.parse_args()
orig = args.archive.resolve() / 'test'
data = args.archive.resolve() / 'LIVNIUM/DATABANK/by-original-location/test'
out = args.output.resolve()
out.mkdir(exist_ok=True, parents=True)
sys.path.insert(0, str(orig))

if args.phase == 'neural':
    import rung3_learned_model as neural
    train = neural.load_hyp(data / 'data/snli_1.0_train.jsonl', 1_200_000)
    test = neural.load_hyp(data / 'data/snli_1.0_test.jsonl', 300_000)
    vocab = sorted(set(train) | set(test))
    ids = {byte: i for i, byte in enumerate(vocab)}
    features, labels = neural.make_examples(np.array([ids[b] for b in test]), 8, len(vocab))
    model = neural.NeuralNGram(len(vocab), K=8, d=32, H=256)
    with np.load(orig / 'rung3_ckpt.npz', allow_pickle=False) as ck:
        for i, parameter in enumerate(model.params):
            parameter[...] = ck[f'b{i}']
    result = dict(train=len(train), test=len(test), testOnly=sorted(set(test)-set(train)),
                  parameters=model.n_params(), neuralBpc=model.loss_bits(features, labels))
    extra = set(test)-set(train)
    result['firstTestOnlyOffset'] = next((i for i, b in enumerate(test) if b in extra), None)
    (out / 'neural.json').write_text(json.dumps(result, indent=2))
else:
    import rung2_lib as helpers
    import rung2_livnium as char
    import rung2_livnium_word as word
    import rung2_learned_vs_baselines as standalone
    helpers.SNLI_DIR = standalone.SNLI_DIR = data / 'livnium-sacred-v2/data/snli'
    helpers.ANLI_DIR = standalone.ANLI_DIR = data / 'anli_data'
    helpers.HERE = char.HERE = word.HERE = out
    if args.phase == 'phased':
        for source in [helpers, char, word]:
            source.phase_snli()
            source.phase_anli()
        helpers.phase_combine()
    else:
        stored = helpers.Enc()
        encoder = standalone.GloveEncoder.__new__(standalone.GloveEncoder)
        encoder.kv = {word: stored.M[i] for word, i in stored.idx.items()}
        encoder.dim = stored.dim
        for split in ['snli', 'anli']:
            result = getattr(standalone, f'run_{split}')(encoder, [])
            (out / f'standalone-{split}.json').write_text(json.dumps(result, indent=2))
