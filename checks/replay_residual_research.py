"""Recheck the observer, global-rotation specification, and selected dependency artifacts.

Usage: python3 checks/replay_residual_research.py "/path/to/ALL LIVNIUM"
The rotation walk is a reference implementation of the conversation specification.
The observer and calibration checks invoke the archived implementations.
"""
import argparse
from collections import Counter
from hashlib import sha256
from itertools import permutations, product
import json
from pathlib import Path
import random
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory


def check_meta(archive):
    sys.path.insert(0, str(archive/'Livnium-Project/recovered/quantum/python-lab'))
    from core.classical.livnium_core_system import LivniumCoreSystem
    from core.meta.calibration_engine import CalibrationEngine

    system = LivniumCoreSystem()
    engine = CalibrationEngine(system)
    observer = engine.meta_observer
    observer.capture_state()
    # Two face-center cells. Both start with the same symbolic weight.
    left, right = (system.get_cell(c) for c in [(-1,0,0), (1,0,0)])
    assert left.symbolic_weight == right.symbolic_weight == 9
    left.symbolic_weight, right.symbolic_weight = 10, 8
    pre = observer.detect_invariance_drift()
    anomalies = engine.anomaly_detector.detect_all_anomalies()
    decision = engine.adaptive_calibration()
    after = [left.symbolic_weight, right.symbolic_weight]
    repair = engine.auto_repair()
    restored = [left.symbolic_weight, right.symbolic_weight]
    assert not pre['drift_detected'] and not decision['calibrated'] and after == [10,8]
    assert repair['repairs_performed']==2 and restored == [9,9]
    print('observer', pre['sw_drift'], [(a.type,a.location) for a in anomalies],
          decision['calibrated'], after, 'explicit repair', restored)


def rotate_walk(side, shuffled):
    k = side//2
    points = list(product(range(-k, k+1), repeat=3))
    positions = {p:i for i,p in enumerate(points)}
    identity = tuple(range(len(points)))
    maps = []
    for perm in permutations(range(3)):
        sign = (-1)**sum(perm[i]>perm[j] for i in range(3) for j in range(i+1,3))
        for sx,sy,sz in product([-1,1], repeat=3):
            if sign*sx*sy*sz != 1:
                continue
            dest = [positions[(sx*p[perm[0]],sy*p[perm[1]],sz*p[perm[2]])] for p in points]
            # Pull back from each destination to its old source position.
            maps.append(tuple(dest.index(i) for i in identity))
    inv = [tuple(m.index(i) for i in identity) for m in maps]
    assert len(set(maps)) == 24 and all(m in maps for m in inv)
    exposure = [sum(abs(x)==k for x in p) for p in points]
    assert all([exposure[i] for i in m] == exposure for m in maps)
    seed = list(identity)
    if shuffled:
        random.Random(42).shuffle(seed)
    state = tuple(seed)
    def wire(s):
        return struct.pack(f'<{1+len(s)}I',side,*s)
    seen = {wire(state)}
    first_repeat = None
    rng = random.Random(42)
    for step in range(1,10001):
        op = rng.randrange(24)
        after = tuple(state[i] for i in maps[op])
        assert sorted(after)==list(identity)
        assert wire(tuple(after[i] for i in inv[op])) == wire(state)
        image = wire(after)
        if image in seen and first_repeat is None:
            first_repeat = step
        seen.add(image)
        state = after
    assert len(seen)==24
    print('phase one',side,'shuffled',shuffled,'distinct',len(seen),'first repeat',first_repeat,
          'class counts',sorted(Counter(exposure).items()),'total weight',9*sum(exposure))


def provenance(archive, temp, use_lean):
    test = archive/'test'
    base = test/'lab/infected'
    roots = [base, base/'python/clean-nova-livnium/archives-local',
             base/'workspace/clean-nova-livnium/archives-local']
    manifests = []
    lean_pairs = []
    expected_offsets = []
    witnessed = []
    for root in roots:
        checkout = root/'ecw-BT/wikipedia/wiki_extractor_src'
        def git(*args):
            return subprocess.check_output(['git','-C',str(checkout),*args])
        commit = git('rev-parse','HEAD').decode().strip()
        tree = git('rev-parse','HEAD^{tree}').decode().strip()
        entries = git('ls-tree','-rz','HEAD').split(b'\0')[:-1]
        manifest = []
        discrepancies = []
        for entry in entries:
            meta, name = entry.split(b'\t',1)
            mode, typ, blob = meta.decode().split()
            path = checkout/name.decode()
            saved = git('cat-file', 'blob', blob)
            current = path.read_bytes()
            if saved != current:
                offset = next((i for i,(x,y) in enumerate(zip(saved,current)) if x != y), min(len(saved),len(current)))
                discrepancies.append((name.decode(),offset,len(saved),len(current),saved[offset],current[offset]))
                expected_offsets.append(('different',offset))
            else:
                expected_offsets.append(('same',len(saved)))
            if use_lean:
                blob_path = temp/blob
                blob_path.write_bytes(saved)
                lean_pairs.extend([str(blob_path),str(path)])
            manifest.append((name.decode(), sha256(saved).hexdigest()))
        print('WikiExtractor',commit,tree,git('remote','get-url','origin').decode().strip(),
              len(entries),'working file discrepancies',discrepancies)
        manifests.append(manifest)
        witnessed.append(discrepancies)
    assert manifests[0]==manifests[1]==manifests[2]
    expected_changes = [('wikiextractor/WikiExtractor.py',5767,22719,22824,114,35),
                        ('wikiextractor/extract.py',12804,64233,64431,39,40)]
    assert all(row == expected_changes for row in witnessed)
    if use_lean:
        checker = Path(__file__).resolve().with_name('CompareTracked.lean')
        output = subprocess.check_output(['lean','--run',str(checker),*lean_pairs],text=True).splitlines()
        observed = [(row.split()[0],int(row.split()[1])) for row in output]
        assert observed == expected_offsets
        print('Lean compared 36 committed blobs against 36 working files, 30 exact matches and 6 differences')
    package=json.loads((test/'GitNexus-main/gitnexus/package.json').read_text())
    print('GitNexus metadata',package['author'],package['version'],package['repository']['url'])
    for rel in ['cult/livngo-ui-main/ios','flutter/livnium/ios']:
        locks = [(archive/rel/f).read_bytes() for f in ['Podfile.lock','Pods/Manifest.lock']]
        print('iOS lock data',rel, list(map(len, locks)), 'match',locks[0]==locks[1])
    model=archive/'Livnium-Project/.local/baselines/all-MiniLM-L6-v2'
    print('MiniLM',json.loads((model/'config.json').read_text())['hidden_size'],
          sha256((model/'model.safetensors').read_bytes()).hexdigest())

if __name__ == '__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('archive',type=Path)
    p.add_argument('--lean',action='store_true',help='also compare all committed vs working bytes using Lean on PATH')
    args=p.parse_args()
    root=args.archive.resolve()
    sys.dont_write_bytecode=True
    check_meta(root)
    for n in [3,5]:
        for shuffled in [False,True]:
            rotate_walk(n,shuffled)
    with TemporaryDirectory() as temp:
        provenance(root, Path(temp), args.lean)
