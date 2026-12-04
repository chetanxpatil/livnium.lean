"""Regenerate the Lean fixture from archived CNFs, CSPs, signed graphs and the K17 checkpoint."""
import argparse
import hashlib
import io
import itertools
import json
import pickle
import pickletools
from pathlib import Path

def generate(base):
    archive = base / 'test/lab/infected/python/clean=noba=back/arch-archive'
    bench = archive/'benchmark'
    hashes = {}
    def raw(path):
        data=path.read_bytes()
        hashes[str(path.relative_to(base))]=hashlib.sha256(data).hexdigest()
        return data
    def read(path):
        return json.loads(raw(path))
    sat=read(bench/'sat/sat_results.json')['livnium']
    csp=read(bench/'csp/csp_results.json')['livnium']
    cut=read(bench/'max_cut/max_cut_results.json')
    out=['import Std','','/-! Source-derived fixtures. CNF literals use bit i for DIMACS variable i+1.',
         'Graph edges pack two zero-based endpoints (ten bits each) and a negative-weight bit.',
         'The original input SHA-256 values are at the bottom of this file. -/',
         'namespace Livnium.HistoricalSearchData','','def sat : List (Nat × List (Nat × Nat)) := [']
    records=[]
    for row in sat:
        assert row['solved']
        clauses=[]
        for ln in raw(bench/'sat/satlib/test'/row['file']).decode().splitlines():
            if not ln.strip() or ln.startswith(('c','p','%')):continue
            ns=list(map(int,ln.split()))
            assert ns[-1]==0 and 0 not in ns[:-1]
            clauses.append(tuple(sum(1 << (abs(n)-1) for n in set(ns[:-1]) if (n>0)==positive) for positive in (True,False)))
        a=row['assignment']; assert len(a)==row['num_vars'] and len(clauses)==row['total_clauses']
        mask=sum(1<<(int(v)-1) for v,value in a.items() if value)
        passed=[bool((mask & yes) or (~mask & no)) for yes,no in clauses]
        records.append((row['file'],sum(passed),len(passed),next((i+1 for i,x in enumerate(passed) if not x),None)))
        out+=['  -- '+row['file'],f'  ({hex(mask)}, ['+', '.join(f'({hex(y)},{hex(n)})' for y,n in clauses)+']),']
    out[-1]=out[-1][:-1]+']'
    out+=['','structure Csp where','  assignment : List Nat','  distinctGroups : List (List Nat)','  diagonals : List (Nat × Nat × Nat)','','def csp : List Csp := [']
    cspScores=[]
    for row in csp:
        assert row['solved']
        problem=read(bench/'csp/csplib/test'/row['file'])
        variables=list(problem['variables']);vals=[row['assignment'][k] for k in variables]
        assert all(v in problem['variables'][k] for k,v in zip(variables,vals))
        groups=[]; diags=[]; passed=[]
        for constraint in problem['constraints']:
            ind=[variables.index(k) for k in constraint['vars']]
            if constraint['type'] in ('all_different','not_equal'):
                groups.append(ind);passed.append(len({vals[i] for i in ind})==len(ind))
            else:
                assert constraint['type']=='diagonal'
                i,j=ind;k=abs(constraint['row_i']-constraint['row_j'])
                diags.append((i,j,k));passed.append(abs(vals[i]-vals[j])!=k)
        cspScores.append((row['file'],sum(passed),len(passed)))
        out+=['  -- '+row['file'],f'  ⟨{vals}, {groups}, {diags}⟩,']
    out[-1]=out[-1][:-1]+']'
    out+=['','structure Graph where','  blocks : List (Nat × Nat)','  solverSide : Nat','  greedySide : Nat','','def signedGraphs : List Graph := [']
    cuts=[]
    for source,greedy in zip(cut['livnium'],cut['greedy']):
        name=source['file']; assert name==greedy['file']
        if name not in ('G11','G12','G13'):continue
        lines=raw(bench/'max_cut/gset'/name).decode().splitlines()
        size,edge_count=map(int,lines[0].split())
        edges=[tuple(map(int,l.split())) for l in lines[1:] if l.strip()]
        assert len(edges)==edge_count and all(1<=a<=size and 1<=b<=size and s in (-1,1) for a,b,s in edges)
        code=[(a-1)+((b-1)<<10)+(int(w==-1)<<20) for a,b,w in edges]
        blocks=[(len(code[i:i+32]),sum(n<<(21*j) for j,n in enumerate(code[i:i+32]))) for i in range(0,len(code),32)]
        partitions=[];score=[]
        for rec in (source,greedy):
            p=rec['partition']
            assert set(map(int,p))==set(range(size)) and set(p.values())=={0,1}
            mask=sum(1<<int(v) for v,b in p.items() if b)
            partitions.append(mask)
            weights=[w for a,b,w in edges if p[str(a-1)]!=p[str(b-1)]]
            assert len(weights)==rec['cut_size']
            score.append((len(weights),sum(weights)))
        cuts.append((name,score));out+=['  -- '+name,'  ⟨[',',\n'.join(f'    ({n},{hex(bits)})' for n,bits in blocks),f'  ], {hex(partitions[0])}, {hex(partitions[1])}⟩,']
    out[-1]=out[-1][:-1]+']'
    path=base/'LIVNIUM/MODEL/by-original-location/core/learn/ramsey/experiments/ramsey/checkpoints/ramsey_k17_k4.ckpt'
    data=raw(path)
    allowed=set('PROTO FRAME EMPTY_DICT MEMOIZE MARK SHORT_BINUNICODE BININT1 BININT2 BININT BINFLOAT TUPLE2 TUPLE3 BINGET LONG_BINGET SETITEMS STOP'.split())
    assert all(op.name in allowed for op,_,_ in pickletools.genops(data))
    class SimpleData(pickle.Unpickler):
        def find_class(self, module, name): raise ValueError('unexpected class')
    colors=SimpleData(io.BytesIO(data)).load()['best_coloring']
    assert set(colors)==set(itertools.combinations(range(17),2)) and set(colors.values())=={0,1}
    mask=sum(colors[e]<<i for i,e in enumerate(itertools.combinations(range(17),2)))
    cliques=[[v for v in itertools.combinations(range(17),4) if all(colors[e]==c for e in itertools.combinations(v,2))] for c in (0,1)]
    out+=['',f'def checkpointBits : Nat := {hex(mask)}','','/- Original source files and SHA-256 digests.']
    out += [f'{digest}  {name}' for name,digest in sorted(hashes.items())]
    out+=['-/','end Livnium.HistoricalSearchData','']
    return '\n'.join(out),dict(sat=records,csp=cspScores,signed=cuts,cliques=cliques)

if __name__=='__main__':
    args=argparse.ArgumentParser(description=__doc__)
    args.add_argument('archive',type=Path)
    args.add_argument('fixture',type=Path)
    p=args.parse_args()
    lean,report=generate(p.archive)
    p.fixture.write_text(lean)
    print(json.dumps(report,indent=2))
