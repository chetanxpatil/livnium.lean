"""Recount the six archived NLI basins and logistic baseline, retaining every prediction."""
from pathlib import Path
import json
import random
import sys
import types

import numpy as np
from sklearn.linear_model import LogisticRegression

def run(archive: Path, output: Path):
    root = archive / 'test'
    sys.path.insert(0, str(root))
    sys.dont_write_bytecode = True
    from demo_karma import KarmicBasinField
    from nova_basin_store import NovaBasinStore

    # This historical script runs training at module scope. Read the same
    # definitions prefix as its companion audit, keeping original scoring functions.
    path = root / 'experiment_snli.py'
    audit = (archive / 'LIVNIUM_MEMORY/NLI_LANGUAGE_AUDIT_PROBE.py').read_text()
    import ast
    node = next(f for f in ast.parse(audit).body if isinstance(f,ast.FunctionDef) and f.name=='load_experiment_feature_module')
    em = {'ROOT':root,'types':types}
    exec(compile(ast.Module(body=[node],type_ignores=[]),str(path),'exec'),em)
    feature=em['load_experiment_feature_module']()
    data=archive/'LIVNIUM/DATABANK/by-original-location/test/data'
    train=feature.load_snli(str(data/'snli_1.0_train.jsonl'),5000,42)
    dev=feature.load_snli(str(data/'snli_1.0_dev.jsonl'),500,99)
    labels=feature.LABELS
    def unpack(rows):
        return np.array([feature.encode_pair(p,h) for p,h,_ in rows]), np.array([labels.index(y) for _,_,y in rows])
    xt,yt=unpack(train);xx,yy=unpack(dev)
    model=LogisticRegression(max_iter=1000,C=1.0).fit(xt,yt)
    columns={'gold':yy.tolist(),'logistic':model.predict(xx).tolist()}
    for cheat in (False, True):
        for mode in ('naive_pull','naive_both','karmic'):
            field=KarmicBasinField(rng=random.Random(42),spawn_distance=.30,decay_eta=.08,max_decay_budget=.10)
            store=NovaBasinStore(field,store_path=str(root/'state/exp_snli'/f'{mode}_cheat{cheat}'/'basin.json'))
            predictions=[]
            for premise,hypothesis,gold in dev:
                x=feature.encode_pair(premise,hypothesis,cheat_label=gold if cheat else None)
                if mode=='naive_pull':
                    scores=[store.score(x,label_good=y,label_bad=None,mode=mode)[0] for y in labels]
                else:
                    scores=[sum(store.score(x,label_good=y,label_bad=o,mode=mode)[2] for o in labels if o!=y)/2 for y in labels]
                predictions.append(max(range(len(labels)),key=scores.__getitem__))
            columns[mode+('-planted' if cheat else '')]=predictions
    output.mkdir(parents=True,exist_ok=True)
    for name,ids in columns.items():
        (output/('basin-'+name+'.json')).write_text(json.dumps(ids))
        print(name,len(ids),sum(x==y for x,y in zip(ids,columns['gold'])))

if __name__=='__main__':
    run(Path(sys.argv[1]),Path(sys.argv[2]))
