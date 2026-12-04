"""Match the eight native replay exports to every label column in the Lean proof.

From the project directory: python3 checks/check_classifier_replays.py /path/to/eight-run-exports
"""
import argparse
import json
from pathlib import Path
import re

def planes(values):
    if len(values) != 1500 or any(x not in (0,1,2) for x in values):
        raise ValueError('expected 1500 three-class predictions')
    return tuple(sum(((v >> bit) & 1) << i for i,v in enumerate(values)) for bit in (0,1))

def fixture(file):
    return {name:(int(lo,16),int(hi,16)) for name,lo,hi in re.findall(
        r'def (\w+) : Planes :=\s*⟨0x([0-9a-f]+),\s*0x([0-9a-f]+)⟩',file.read_text())}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('exports',type=Path)
    exports=parser.parse_args().exports
    project=Path(__file__).resolve().parents[1]
    observed={}
    rows=[json.loads(line) for line in (project/'remaining/classifier-rows.jsonl').read_text().splitlines()]
    for tag in ('hhh','hhc','hch','hcc','chh','chc','cch','ccc'):
        src=json.loads((exports/(tag+'.json')).read_text())
        if src['labels']!=['entailment','neutral','contradiction'] or len(src['passes'])!=3:
            raise ValueError(f'classes or pass count differ for {tag}')
        if src['ids']!=[r['pair_id'] for r in rows] or src['source_lines']!=[r['source_line'] for r in rows]:
            raise ValueError(f'row identities differ for {tag}')
        if src['gold']!=[src['labels'].index(r['gold']) for r in rows]:
            raise ValueError(f'gold labels differ for {tag}')
        observed['gold']=planes(src['gold'])
        for n,snapshot in enumerate(src['passes'],1):
            name=tag+'Pass'+str(n)
            if n==3 and tag in ('hhh','ccc'):
                name='oldFinal' if tag=='hhh' else 'newFinal'
                swap='netOnOldFinal' if tag=='hhh' else 'pullOnNewFinal'
                alternate='c' if tag=='hhh' else 'h'
                observed[swap]=planes(snapshot[alternate])
            observed[name]=planes(snapshot[tag[0]])
    if observed!=fixture(project/'Livnium/ClassifierHistory.lean'):
        raise ValueError('the replayed native prediction bytes differ from the Lean fixtures')
    prior=fixture(project/'Livnium/ResidualAnchorScores.lean')
    if observed['newFinal']!=prior['devStandard'] or observed['gold']!=prior['devGold']:
        raise ValueError('the new replay differs from the previous 608-run fixture')
    print('All 24 trained prediction columns, both frozen-model controls, and gold labels match.')
    print('All 1,500 current predictions and gold labels also match the earlier 608-run fixture.')

if __name__=='__main__':
    main()
