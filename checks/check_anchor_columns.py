"""Compare exported classifier labels with every integer bit plane in the Lean file.

Pass a directory of JSON files produced by replay_anchor_limits.py --export-dir.
"""
from pathlib import Path
import argparse
import json
import re

CONFIGS = {
    'Standard': 'baseline-semantic-karmic', 'Near': 'near-semantic-karmic',
    'Nearest': 'nearest-semantic-karmic', 'Expanded': 'expanded-semantic-karmic',
    'ConstantReward': 'annealing-semantic-karmic', 'Minilm': 'baseline-light-karmic',
    'Combined': 'combined-light-karmic', 'Pull': 'baseline-semantic-naive_pull',
    'Both': 'baseline-semantic-naive_both',
}

def compare(name, values, fixture):
    if set(values)-{0,1,2}:
        raise ValueError(f'unexpected label in {name}')
    expected = tuple(sum(((v>>bit)&1)<<i for i,v in enumerate(values)) for bit in [0,1])
    if fixture.get(name) != expected:
        raise ValueError(f'bit plane mismatch in {name}')

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('exports',type=Path)
    exports=p.parse_args().exports
    source=Path(__file__).resolve().parents[1]/'Livnium/ResidualAnchorScores.lean'
    defs=re.findall(r'private def (\w+) : Planes := ⟨0x([0-9a-f]+), 0x([0-9a-f]+)⟩',source.read_text())
    fixture={name:(int(lo,16),int(hi,16)) for name,lo,hi in defs}
    for split,n in [('dev',1500),('test',9824)]:
        for tag,run in CONFIGS.items():
            data=json.loads((exports/f'{run}-{split}.json').read_text())
            if len(data['pred']) != n or len(data['gold']) != n:
                raise ValueError(f'incorrect number of rows for {run}-{split}')
            compare(split+tag, data['pred'],fixture)
            compare(split+'Gold',data['gold'],fixture)
    print('All 18 prediction columns and both gold-label columns matched the Lean source.')

if __name__=='__main__':
    main()
