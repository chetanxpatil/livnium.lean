"""Replay bounded archive controls. First argument is the ALL LIVNIUM directory."""
import ast
import contextlib
import csv
import importlib
import tempfile
import importlib.util
import io
import itertools
import json
import os
from pathlib import Path
import sys
import types

import chess
import numpy as np
import torch
from scipy.stats import spearmanr

sys.dont_write_bytecode = True
root = Path(sys.argv[1]).resolve()
project = root / "Livnium-Project"
kernel = project / "recovered/kernel/livnium-core"
sim = project / "recovered/simulation"
exp = project / "research/experiments"
original = root / "test/lab/infected"
results = {}

def load(name, file):
    spec = importlib.util.spec_from_file_location(name, file)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module

# Pure helpers loaded from the original AST, excluding unrelated training or
# module-level state-file writes. Provide only the dependencies of each helper.
def functions(file, names, env):
    tree = ast.parse(file.read_text())
    wanted = [node for node in tree.body if isinstance(node, ast.FunctionDef) and node.name in names]
    assert len(wanted) == len(names)
    exec(compile(ast.Module(wanted, type_ignores=[]), str(file), "exec"),env)
    return env

def plain(v): return np.asarray(v).tolist()

with contextlib.redirect_stdout(io.StringIO()):
    cpu = load("adder", original / "testss/livnium_computer.py")
results["adder"] = [cpu.cpu.run_gate(a,b) for a,b in itertools.product(range(2),repeat=2)]
circle = load("circular", project / "recovered/shapes/circle/classical/livnium_c_system.py")
results["ring"] = {}
for n in (1,2,7,8,16):
    c = circle.LivniumCSystem(n)
    ids = list(range(1,n+1))
    group = c.rotation_group
    assert all(group.apply_rotation(group.apply_rotation(ids,k),group.get_inverse(k)) == ids for k in range(n))
    results["ring"][n] = c._calculate_total_sw()

stab = load("stabilizer", kernel / "stabilization/src/stabilization/core.py")
st = stab.PerceptStabilizer()
tracker = types.SimpleNamespace(id=7, state=torch.tensor([1.]))
first = st.step([tracker])
for _ in range(8): assert not st.step([])
last = st.step([tracker])
results["tracker"] = [len(first),last[0].age,len(st.stats[7].history),last[0].mass]

cpu = load("reference", kernel / "memory/bpu/_src/reference_cpu.py").ReferenceCPU
def column(x): return torch.tensor([[x]],dtype=torch.float32)
results["collapse"] = [cpu.collapse(column(1),column(0),column(30),steps=n).item() for n in (0,1,2)]

geo = functions(original / "test/livnium_hierarchical_folding.py",
                ["generate_24_rotations"], {"List":list,"np":np})
mats = geo["generate_24_rotations"]()
results["rotations"] = [len(mats),len({tuple(m.flatten()) for m in mats}),
                        sum(round(np.linalg.det(m)) == 1 for m in mats)]
journal = []
ops = functions(original / "test2/livnium_learn_bench.py",["update_policy"],
                {"Dict":dict,"append_journal":journal.append})
policy = {}
for d in (1,-1): ops["update_policy"](policy,"toy",d)
results["journal"] = [policy,journal]

v1 = load("cortex_v1",sim/"cortex-v1/livnium_cortex_v1.py")
rotations = v1.generate_all_24_so3_su2()
same_sign = opposite_sign = 0
for a,b in itertools.product(rotations,repeat=2):
    u = a["U_su2"] @ b["U_su2"]
    rep = v1.rotation_matrix_to_su2(a["M_so3"] @ b["M_so3"])
    same_sign += np.allclose(u,rep)
    opposite_sign += np.allclose(u,-rep)
results["spin_lift"] = [int(same_sign),int(opposite_sign)]

q = load("island",project / "recovered/quantum/python-lab/quantum/islands/core/kernel.py")
control = q.LivniumQubit((0,0,0),1,[0,1])
target = q.LivniumQubit((0,0,1),1,[1,0])
p = q.EntangledPair.create_from_qubits(control,target)
before = np.abs(p.state4)**2
p.apply_cnot()
results["cnot"] = [plain(before),plain(np.abs(p.state4)**2)]
projection = functions(original / "test6/livnium_md5_core_v7_cpu.py",
                       ["byte_to_coords_canonical"],{"np":np})
coords = projection["byte_to_coords_canonical"](bytes(range(256)))
results["byte_grid"] = [plain(coords[0]),plain(coords[49]),len(np.unique(coords,axis=0))]

gov = exp / "Rule-Economy-Governance"
eco = load("economy",gov/"livnium_cube_economy.py")
judge = load("judges",gov/"livnium_cube_economy_judges.py")
results["election"] = [eco.run_region([0,1],np.array(reports),np.array([1,3]),rounds=60)[0]
                       for reports in ([0.,2.],[2.,0.])]
results["judges"] = [judge.run_region(np.array([0.]),np.array([1.]),np.array([True]),1)[0],
                     judge.run_region(np.array([0.,0.]),np.array([1.,3.]),np.array([True,True]),1,rounds=1)[0]]
reports = np.array([0.,5.,5.])
results["median"] = [np.median(reports),np.median(reports[np.abs(reports-0) < 5/2])]

# Import this historical package independently of the newer consolidated core.
sys.path.insert(0,str(root / "test"))
legacy = load("legacy_chess",exp / "Games/evaluate_chess_legacy.py")
white = chess.Board(); black = white.copy(); black.turn = chess.BLACK
p1 = legacy.encode_board(white).cell_to_symbol
p2 = legacy.encode_board(black).cell_to_symbol
results["chess"] = [white.fen(),black.fen(),p1==p2,len(p1)]

oldcore = original / "LIVNIUM_CORE_COLLECTED/clean-nova-livnium/livnium/kernel"
# The package has the same name as the unrelated chess module; isolate it.
pkg = types.ModuleType("archive_kernel"); pkg.__path__ = [str(oldcore)]
sys.modules[pkg.__name__] = pkg
ledger = load("archive_kernel.ledgers",oldcore/"ledgers.py").Ledger()
state = lambda v: types.SimpleNamespace(vector=lambda:v, norm=lambda:abs(v))
results["ledger_changing_norm"] = ledger.validate(state(1),state(2))
# Fixed fixtures from the evaluator, scored independently of training.
csv_path = project / ".local/verification/noun-quality/stsb-test.pairs.csv"
with csv_path.open() as f:
    pairs = list(csv.DictReader(f))
gold = [float(row["gold"]) for row in pairs]
results["benchmark"] = {name:float(spearmanr(gold,[float(row[name]) for row in pairs]).statistic)
                        for name in ["collapse_raw","mean_raw","collapse_clean","mean_clean","minilm"]}
results["benchmark"]["n"] = len(pairs)

embed = root / "test/lab/embedding/livnium"
pkg = types.ModuleType("archive_embed"); pkg.__path__ = [str(embed)]
sys.modules[pkg.__name__] = pkg
get = lambda mod: importlib.import_module("archive_embed."+mod)
lattice = get("lattice").Lattice(n=3)
initial = get("state").LivniumState.from_symbols(lattice,[str(i) for i in range(27)])
swap = get("transforms").SwapSymbol(*lattice.coords[:2])
energy = get("energy").EnergyModel(symbol_values={},lambda_mismatch=0)
with tempfile.TemporaryDirectory() as td:
    log = Path(td)/"log.jsonl"
    engine = get("search").SearchEngine([swap],energy,log_path=log)
    first = engine.step(initial,0)
    second = engine.step(first.state,1)
    receipts = [json.loads(line) for line in log.read_text().splitlines()]
    results["swap_trace"] = [len(receipts),first.accepted,second.accepted,
                             first.state.cell_to_symbol!=initial.cell_to_symbol,
                             second.state.cell_to_symbol==initial.cell_to_symbol,
                             [r["accept_probability"] for r in receipts]]
print(json.dumps(results,indent=2))
