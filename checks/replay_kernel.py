"""Replay each compiled module with the official Lean 4.36.0 kernel checker.

From the built project directory: lake env python3 checks/replay_kernel.py
"""
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
sources = {f"Livnium.{s.stem}" for s in (root / "Livnium").glob("*.lean")}
imports = (root / "Livnium.lean").read_text().splitlines()
modules = [line.removeprefix("import ") for line in imports if line.strip()]
if len(set(modules)) != len(modules) or set(modules) != sources:
    sys.exit("The import module does not match the set of proof files.")
if not all(re.fullmatch(r"Livnium\.\w+", name) for name in modules):
    sys.exit("Unexpected module name.")
env = dict(os.environ, LEAN_NUM_THREADS="1")

def replay(name):
    result = subprocess.run(["leanchecker", "-v", name], cwd=root, env=env,
                            capture_output=True, text=True)
    if result.returncode:
        sys.exit(f"{name}: checker exited {result.returncode}\n{result.stdout}{result.stderr}")
    if result.stdout.strip() != f"replaying {name}":
        sys.exit(f"Unexpected checker output for {name}: {result.stdout}")
    print(result.stdout.strip(), flush=True)

with ThreadPoolExecutor(max_workers=2) as pool:
    for _ in pool.map(replay, modules):
        pass
# CLI module selection uses prefix matching. Call the stock replay routine
# directly to check exactly the root import file as a final, isolated process.
subprocess.run(["lean", "checks/ReplayUmbrella.lean"], cwd=root, env=env, check=True)
