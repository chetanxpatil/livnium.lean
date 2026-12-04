"""Run with an ALL LIVNIUM path and either sudoku or games. Results go to stdout."""
from collections import Counter
from copy import deepcopy
import json, random, runpy, sys
from pathlib import Path

import numpy as np

base = Path(sys.argv[1]).resolve()
test = base / 'test'
sys.dont_write_bytecode = True
sys.path.insert(0, str(test))


def sudoku():
    import livnium_sudoku as s
    audit = runpy.run_path(str(base/'LIVNIUM_MEMORY/SUDOKU_AUDIT_PROBE.py'))
    s.rng = np.random.default_rng(0)
    x,y = s.make_training()
    model = s.MLPClassifier(hidden_layer_sizes=(128,),max_iter=120,random_state=0).fit(x,y)
    # A separate training-only location model using the generator. The held-out masks
    # and solution sequence match the original archived probe exactly.
    test_rng = s.rng
    s.rng = np.random.default_rng(81)
    freq = np.ones((9,9,9), dtype=int)
    for _ in range(60):
        grid=s.random_solution()
        for r,c in np.ndindex(9,9):
            freq[r,c,grid[r,c]-1]+=1
    s.rng=test_rng
    totals=Counter()
    expected=0.
    for _ in range(20):
        target=s.random_solution()
        for _ in range(4):
            keep=s.rng.random((9,9))<s.rng.uniform(.3,.8)
            grid=s.wrap(np.where(keep,target,0))
            empty=np.argwhere(grid==0)
            probs=model.predict_proba(np.array([s.cell_feat(grid,r,c) for r,c in empty]))
            for (r,c),prob in zip(empty,probs):
                labels=audit['candidates_9x9'](grid,r,c)
                gold=target[r,c]
                totals['cells']+=1
                totals['model']+=int(prob.argmax()+1==gold)
                totals['legal_model']+=int(max(labels,key=lambda k:prob[k-1])==gold)
                totals['smallest']+=int(min(labels)==gold)
                totals['location']+=int(freq[r,c].argmax()+1==gold)
                expected+=1/len(labels)
    sol=np.array([[(r*3+r//3+c)%9+1 for c in range(9)] for r in range(9)])
    erase=np.array([[(r==0 or c==0 or (r//3,c//3)==(0,0)) and sol[r,c] in (1,2) for c in range(9)] for r in range(9)])
    p=np.where(erase,0,sol)
    q=np.where(p==1,2,np.where(p==2,1,p))
    counts=[audit['count_solutions_9x9'](g.copy(),cap=2) for g in [p,q]]
    return dict(train_size=len(y),train_correct=int((model.predict(x)==y).sum()),**totals,expected_random=expected,board=p.tolist(),holes=np.argwhere(erase).tolist(),feature=s.cell_feat(s.wrap(p),0,0).astype(int).tolist(),same_input=bool(np.array_equal(s.cell_feat(s.wrap(p),0,0),s.cell_feat(s.wrap(q),0,0))),solution_counts=counts)

def games():
    g=runpy.run_path(str(base/'LIVNIUM_MEMORY/GAMES_AUDIT_PROBE.py'))
    t=g['ttt']
    t.minimax_move=g['cached_minimax_move']
    field,_=g['train_ttt_field'](42,500)
    results={}
    for opp in ['Random','Heuristic','Minimax']:
        online=deepcopy(field); frozen=deepcopy(field); outcome=[]
        for s in range(64):
            pair=[]
            for f in [online,frozen]:
                label,history=t.play_match(opp,f,random.Random(8120+s),use_basins=True,use_o_repulsion=True)
                pair.append(label)
                if f is online:g['update_ttt_field'](f,label,history)
            outcome.append(pair)
        def counts(f):return {label:sum(a.count for a in group) for label,group in f.anchors.items()}
        assert counts(field)==counts(frozen)
        results[opp]=dict(online=dict(Counter(x for x,y in outcome)),frozen=dict(Counter(y for x,y in outcome)),before=counts(field),after=counts(online),outcomes=outcome)
    demo=g['shuffled_puzzle'](40,99); distances=g['puzzle_distance_map']()
    permutation=list(range(10));random.Random(7).shuffle(permutation)
    return dict(matches=results,sliding=demo,depth=distances[demo],sorting=permutation,swaps=g['direct_place_steps'](permutation))

if __name__=='__main__':
    mode=sys.argv[2]
    data={'sudoku':sudoku,'games':games}[mode]()
    print(json.dumps(data,indent=2))
