"""Run with the ALL LIVNIUM path. Results go to stdout."""
from pathlib import Path
from types import SimpleNamespace
import ast, runpy, sys, json
import numpy as np
from sklearn.decomposition import PCA
from sklearn.linear_model import LinearRegression
from sklearn.metrics import r2_score
sys.dont_write_bytecode=True
root=Path(sys.argv[1]).resolve()
bench=root/'test/lab/infected/python/clean=noba=back/arch-archive/benchmark'
def decoder(kind):
    p=bench/kind/(kind+'_solver_livnium.py')
    f=next(f for f in ast.parse(p.read_text()).body if isinstance(f,ast.FunctionDef) and f.name=='decode_assignment_from_basin')
    ns={};exec(compile('from __future__ import annotations\n'+ast.unparse(f),str(p),'exec'),ns)
    return ns[f.name]
cell=SimpleNamespace(symbolic_weight=15)
system=SimpleNamespace(get_cell=lambda coord:cell)
get_sat=decoder('sat');get_csp=decoder('csp')
sat=[get_sat(b,system,1,{'var_1':[(0,0,0)]}) for b in ('candidate-A','candidate-B')]
csp=[get_csp(b,system,SimpleNamespace(var_names=['X'],variables={'X':list(range(5))}),{'X':[(0,0,0)]}) for b in ('candidate-A','candidate-B')]
cipher=runpy.run_path(str(root/'test/livnium.core-0.0.1/experiments/crypto/aes32_simple.py'))['AES32']()
key=bytes.fromhex('12345678'); p=bytes.fromhex('9abcdef0'); enc=cipher.encrypt(p,key); dec=cipher.decrypt(enc,key)
mix=cipher.mix_columns(np.array([1,0,0,0],dtype='uint8'))
step=runpy.run_path(str(root/'test/lab/livnium/packages/livnium_core/src/livnium_core/emergence/rule30.py'))['rule30_step']
def hist(s,k):
    s=np.array(s,dtype='int64')
    code=sum(np.roll(s,-i)*(1<<(k-i-1)) for i in range(k))
    return np.bincount(code,minlength=2**k)/len(s)
def trajectory(seed):
    row=np.random.default_rng(seed).integers(0,2,63).tolist()
    a=[]
    for _ in range(65):
        a.append(hist(row,4))
        row=step(row)
    return a
train=np.array([trajectory(i) for i in range(16)])
test=np.array([trajectory(i) for i in range(16,32)])
X=train[:,:-1].reshape(-1,16);Y=train[:,1:].reshape(-1,16)
proj=PCA(n_components=8,svd_solver='full').fit(X)
reg=LinearRegression().fit(proj.transform(X),Y)
newX=test[:,:-1].reshape(-1,16);newY=test[:,1:].reshape(-1,16)
pred=reg.predict(proj.transform(newX))
frozen=r2_score(newY,pred);persist=r2_score(newY,newX)
original=root/'core/learn/rule30/PHASE3/results'
P=np.load(original/'linear_test_predictions.npy',allow_pickle=False)
T=np.load(original/'trajectory_pca.npy',allow_pickle=False)
print(json.dumps(dict(sat=sat,csp=csp,toy=[p.hex(),enc.hex(),dec.hex()],mix=list(map(int,mix)),mix_twice=list(map(int,cipher.mix_columns_inv(mix))),check4=[''.join(map(str,step(list(map(int,s))))) for s in ['00010011','00011001']],fresh_one_step=frozen,persistence=persist,stored_linear_r2=r2_score(T[-len(P):],P)),indent=2))
