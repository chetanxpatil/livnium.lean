"""Matched frozen sign-of-progress diagnostic on reachable, held-out sliding boards."""
from pathlib import Path
import json,random,runpy,sys
import numpy as np
from sklearn.linear_model import LogisticRegression
sys.dont_write_bytecode=True
base=Path(sys.argv[1]).resolve()
sys.path.insert(0,str(base/'test'))
g=runpy.run_path(str(base/'LIVNIUM_MEMORY/GAMES_AUDIT_PROBE.py'))
b=sorted(g['puzzle_distance_map']())
random.Random(17).shuffle(b)
def edges(boards):
    source=[];pair=[];label=[]
    for state in boards:
        before=g['puzzle_feature'](state)
        for end in g['puzzle_neighbors'](state):
            after=g['puzzle_feature'](end)
            source.append(before);pair.append(before+after);label.append(int(sum(after)<sum(before)))
    return np.array(source),np.array(pair),np.array(label)
S,P,Y=edges(b[:4000])
ST,PT,YT=edges(b[4000:5000])
scores=[]
for train,test in [(S,ST),(P,PT)]:
    clf=LogisticRegression(C=1,max_iter=1000,random_state=17).fit(train,Y)
    scores.append(int((clf.predict(test)==YT).sum()))
print(json.dumps(dict(train=len(Y),test=len(YT),improving=int(YT.sum()),state_correct=scores[0],transition_correct=scores[1])))
