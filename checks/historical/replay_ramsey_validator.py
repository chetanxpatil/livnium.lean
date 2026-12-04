"""Run with the ALL LIVNIUM path, NumPy, setuptools, and a C compiler."""
from pathlib import Path
import ast
import itertools
import tempfile
import shutil
import subprocess
import json
import sys
import typing
import numpy as np

archive = Path(sys.argv[1]).resolve() / 'test/livnium.core-0.0.1/archive'
# Build the original extension in a temporary directory with the active interpreter.
with tempfile.TemporaryDirectory() as tmp:
    for name in ('ramsey_core.c', 'setup_ramsey_core.py'):
        shutil.copyfile(archive / 'ramsey' / name, Path(tmp) / name)
    subprocess.run([sys.executable, 'setup_ramsey_core.py', 'build_ext', '--inplace'],
                   cwd=tmp, check=True, stdout=sys.stderr)
    sys.path.insert(0,tmp)
    import ramsey_core
    sys.path.pop(0)
path=archive/'pre_core_systems/quantum/hierarchical/examples/ramsey_number_solver.py'
cls=next(c for c in ast.parse(path.read_text()).body if isinstance(c,ast.ClassDef) and c.name=='RamseyGraph')
method=next(c for c in cls.body if isinstance(c,ast.FunctionDef) and c.name=='to_coordinates')
ns=dict(Tuple=typing.Tuple)
exec(compile(ast.Module([method],[]),str(path),'exec'),ns)
rows=[]
for n in range(3,7):
    edges=list(itertools.combinations(range(n),2)); powers=np.arange(len(edges),dtype=np.uint32)
    masks=((np.arange(1<<len(edges),dtype=np.uint32)[:,None]>>powers)&1).astype(np.uint8)
    for k in range(3,min(n,4)+1):
        counts=np.zeros(len(masks),dtype=np.uint16)
        for clique in itertools.combinations(range(n),k):
            which=[edges.index(e) for e in itertools.combinations(clique,2)]
            s=masks[:,which].sum(axis=1)
            counts+=(s==0)|(s==len(which))
        out=ramsey_core.batch_check_ramsey_colorings(masks,n,k)
        good=counts==0
        assert np.array_equal(out,good)
        rows.append(dict(n=n,k=k,total=len(masks),valid=int(good.sum()),minimum=int(counts.min()),achieving_minimum=int((counts==counts.min()).sum())))
coords=[]
for valid in (False,True):
    es=list(itertools.combinations(range(5),2))
    colors={e:int(valid and (e[1]-e[0] in (1,4))) for e in es}
    graph=type('Sample',(),{'n':5,'edge_coloring':colors})()
    coords.append(ns['to_coordinates'](graph))
print(json.dumps({'counts':rows,'coordinates':coords},indent=2))
