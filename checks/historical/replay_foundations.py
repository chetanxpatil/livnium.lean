"""Replay sources in ALL LIVNIUM. Run with an archive root and one case name."""
import argparse
import ast
import contextlib
import importlib.util
import io
import json
import os
from pathlib import Path
import sys
import tempfile
import types
import numpy as np
sys.dont_write_bytecode = True

def module(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec)
    sys.modules[name] = m
    spec.loader.exec_module(m)
    return m

parser=argparse.ArgumentParser()
parser.add_argument('archive',type=Path)
parser.add_argument('case',choices=['cool','shell','cascade','funnel','depth','filter','geometry','archive','graph'])
args=parser.parse_args()
base=args.archive
test=base/'test'
mode=args.case
source=lambda name:module(test/(name+'.py'),name)
probe=module(base/'LIVNIUM_MEMORY/CUBE_GEOMETRY_AUDIT_PROBE.py','cg_audit')
out={}
if mode=='cool':
    m=source('livnium_slow_structure')
    z=np.zeros(27); flipped=z.copy(); flipped[13]=np.pi
    out['core']=[len(m.edges),m.energy(z),m.energy(flipped),m.coherence(z),m.coherence(flipped),m.coherence(flipped,m.f>0)]
    for seed in (7,13):
        m.RNG=np.random.default_rng(seed)
        rows=m.run_sweep(np.linspace(3,.05,40))
        out[str(seed)]={k:[rows[0][k],rows[-1][k]] for k in ['coherence','energy']}
elif mode=='shell':
    m=source('livnium_shell_funnel'); rc=m.cube_regions(); sizes=np.bincount(rc)
    for seed in (22,23):
        m.rng=np.random.default_rng(seed)
        for sig in [1.,4.]:
            tr=m.smooth_field_batch(750,sig); te=m.smooth_field_batch(250,sig)
            def score(reg):
                return m.ls_reconstruct(m.pool_encode(tr,reg,27),tr,m.pool_encode(te,reg,27),te)
            out[f'{seed}/{sig}']=[score(rc),np.mean([score(m.random_regions_matched(sizes,52+i)) for i in range(5)]),m.pca_reconstruct(tr,te,27)]
    rows=np.zeros((2,343)); rows[0,0]=1; rows[1,1]=1
    out['collision']=np.max(np.abs(np.diff(m.pool_encode(rows,rc,27),axis=0)))
elif mode=='cascade':
    m=source('livnium_cascade_real')
    for seed in (0,13):
        d=m.load_digits(); x=d.images[:,:7,:7].astype(float).reshape(-1,49)
        np.random.default_rng(seed).shuffle(x); tr,te=x[:1300],x[1300:]
        tr=tr-tr.mean(0);te=te-te.mean(0)
        gr=m.grid_region();sh=m.shell_region()
        out[str(seed)]=[m.ls_var_explained(m.ordered_features(tr,reg),tr,m.ordered_features(te,reg),te,10) for reg in [gr,sh]]+[m.pca_var(tr,te,10)]
    out['grid_sizes']=np.bincount(gr).tolist()
elif mode=='funnel':
    m=source('livnium_funnel_text')
    a=np.repeat(np.array([3,0,1,2,4,5,6])[:,None],3,axis=1)
    b=np.repeat(np.arange(3,10)[:,None],3,axis=1)
    out['cohort_region']=[int(m.place_meaning(c)[0]) for c in (a,b)]
    m.SNLI=base/'LIVNIUM/DATABANK/by-original-location/test/data/snli_1.0_train.jsonl'
    vs,E=m.embeddings(m.load_sentences(40000)); reg=m.place_meaning(E)
    out['source_meaning']=float(np.mean([m.var_explained_by_region(E,reg,seed=s) for s in range(5)]))
    out['source_hash']=float(np.mean([m.var_explained_by_region(E,m.place_hash(vs),seed=s) for s in range(5)]))
    from sklearn.cluster import KMeans
    scores=[]
    for seed in range(5):
        split=np.random.default_rng(seed).permutation(len(E));tr=split[:1600];te=split[1600:]
        bins=np.stack([np.digitize(E[:,j],np.quantile(E[tr,j],np.arange(1,7)/7))-3 for j in range(3)],axis=1)
        signs=np.array([m.directional_region(x) for x in bins])
        groups=KMeans(n_clusters=27,n_init=10,random_state=seed).fit(E[tr,:3]).predict(E[:,:3])
        scores.append([m.var_explained_by_region(E[:,3:],r,seed=seed) for r in (signs,groups)])
    out['target_disjoint_means']=np.mean(scores,axis=0).tolist()
    out['target_disjoint_runs']=scores
elif mode=='depth':
    m=source('livnium_attractor_depth')
    class FixedRHS:
        def __init__(self,seed):
            self.base=np.random.default_rng(0)
            self.rhs=np.random.default_rng(seed).standard_normal(m.NC)
        def integers(self,*a,**kw):return self.base.integers(*a,**kw)
        def standard_normal(self,n):return self.rhs.copy()
    with tempfile.TemporaryDirectory() as d:
        os.environ['MPLCONFIGDIR']=str(Path(d)/'mplconfig')
        m.HERE=d
        for seed in [42,43]:
            m.rng=FixedRHS(seed)
            with contextlib.redirect_stdout(io.StringIO()):m.main()
            obj=json.loads((Path(d)/'livnium_attractor_depth.json').read_text())
            out[str(seed)]={k:[v['rho'],v['errs'][-1],v['halt_work']] for g in obj.values() for k,v in g.items()}
elif mode=='filter':
    m=source('livnium_learned_cube_ae')
    out=probe.autoencoder_probe(m,2,2)
elif mode=='geometry':
    m=source('livnium_rotation_equivariant')
    out['rotation']=probe.rotation_architecture_probe(m)
    e=np.zeros(49);e[0]=1
    out['bias']=[np.flatnonzero(m.rot_vec(e,k)).tolist() for k in range(4)]
    g=source('livnium_geometry_direct')
    out['smooth']=probe.geometry_probe(g)
    m=source('livnium_om_lo_3d')
    out['observer']=probe.om_lo_algebra_probe()
    out['zero_cases']=[m.cos(np.zeros(3),np.ones(3)),m.cos(np.zeros(3),np.zeros(3))]
elif mode=='archive':
    root=test/'lab/infected/python/clean=noba=back/arch-archive'
    f=module(root/'core-o/classical/forces.py','force').GeometricPotential()
    def fp(r):
        return f.compute_forces(np.array([[r,0,0],[0.,0.,0.]]))
    for r in [1.,1.5,1.99,2.01]:
        force=float(fp(r)[0][0,0]);h=1e-5
        out[str(r)]=[force,-(fp(r+h)[1]-fp(r-h)[1])/(2*h),list(f._kernel_smooth_step(r))]
    for pkg,folder in [('ct',root/'core-t'),('ct.classical',root/'core-t/classical'),('ct.search',root/'core-t/search')]:
        m=types.ModuleType(pkg);m.__path__=[str(folder)];sys.modules[pkg]=m
    t=module(root/'core-t/classical/livnium_t_system.py','ct.classical.livnium_t_system')
    u=module(root/'core-t/search/native_dynamic_basin_search.py','ct.search.native_dynamic_basin_search')
    sys1=t.LivniumTSystem()
    before=sys1.get_total_sw();u.apply_dynamic_basin(sys1,[1,2],True)
    out['ledger']=[before,sys1.get_total_sw(),bool(sys1.verify_ledger())]
    sys.path.insert(0,str(test/'lab/flutter/realcore/learn'))
    from quantum.hierarchical.geometry.dual_cube_system import DualCubeSystem,DualState
    c=DualCubeSystem();s=c.add_positive_state((.3,.2,.1),amplitude=1.,phase=0.)
    n=c.move_to_negative_cube(s,1.)
    out['dual']={'pos':len(c.positive_cube.states),'neg':len(c.negative_cube.states),'amplitudes':[float(np.real(s.amplitude)),float(np.real(n.amplitude))],'phase_neg':float(n.phase)}
    n.amplitude=-1
    d=DualState(positive_state=s,negative_state=n)
    out['equal_magnitude_opposite']=[bool(d.is_balanced()),float(np.real(d.get_total_amplitude()))]
elif mode=='graph':
    m=source('livnium_symmetry_spectrum'); L=m.random_laplacian(882)
    edges=[(int(x),int(y)) for x,y in zip(*np.where(np.triu(L,1)==-1))]
    n=L.shape[0]; adj=[[] for _ in range(n)]
    for a,b in edges:adj[a].append(b);adj[b].append(a)
    seen=set();comps=[];parents=[]
    for i in range(n):
        if i in seen:continue
        queue=[i];seen.add(i)
        for v in queue:
            for u in adj[v]:
                if u not in seen:seen.add(u);queue.append(u);parents.append([u,v])
        comps.append(queue)
    out={'edge_count':len(edges),'component_sizes':list(map(len,comps)),'isolates':[i for i,x in enumerate(adj) if not x],'finite_spectral_groups':len(m.distinct_speeds(np.linalg.eigvalsh(L)))}
    grid=m.cube_laplacian(); perm=np.arange(343);perm[0],perm[171]=171,0
    permuted=grid[np.ix_(perm,perm)]
    out['relabel']=[float(grid[0,0]),float(permuted[0,0]),float(np.max(np.abs(np.linalg.eigvalsh(grid)-np.linalg.eigvalsh(permuted))))]
    out['component_sizes'] = list(map(len, comps))
print(json.dumps(out,default=lambda x:x.item() if hasattr(x,'item') else x.tolist(),indent=2))
