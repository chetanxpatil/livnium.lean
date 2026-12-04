"""Rebuild the two integer covariance certificates from the archived float32 checkpoints.

Example:
  python3 replay_bank_variance.py "/path/to/ALL LIVNIUM" --verify Livnium/HistoricalBankVariance.lean

The 64-component direction for each bank is an integer witness. A float64 eigensolver
suggested it by rounding its leading unit vector times 16,384. No eigensolver or
floating-point matrix product is used to check the witness.
"""
import argparse
import hashlib
from fractions import Fraction
from pathlib import Path

import numpy as np
import torch


BASE = Path("LIVNIUM/MODEL/by-original-location/test/lab/infected/workspace/clean-nova-livnium/archives-public/semantics")
BANKS = [
    ("backup", "backups/pure_100k/emergent.pt",
     "7137b012c7adc7aba0358f00a0239e373ae94db29f7e8f2826cfcdb750730bb1",
     [-2048,2046,-2047,-2050,-2053,-2045,2048,-2047,2050,-2052,-2052,2047,-2049,2047,2050,-2049,-2049,2049,-2050,-2049,-2048,2047,-2050,-2046,2049,2029,-2050,-2049,-2050,2045,-2048,-2050,-2049,-2047,-2048,2049,2047,2049,2024,2047,-2046,-2050,2048,2052,2048,2050,2050,2047,2048,-2050,2048,-2050,-2049,2047,2046,2048,2052,2049,-2053,2054,-2050,2047,-2048,2047]),
    ("current", "01_organism/models/emergent.pt",
     "e200b1f94565e4085de0649652b17c3c217899d509828fa0a535dd06a22a7848",
     [-2007,-2051,-2051,2054,-2053,2050,2055,-2025,-1988,-2054,-2050,2057,-2049,-2052,-2051,-2052,-2053,-2052,-2050,2052,2053,2052,-2049,-2055,-2052,-2052,-2050,2055,2047,-2052,2050,2053,2053,2051,-2048,-2050,1991,2054,-2054,-2055,-2052,-2057,-2052,2055,-2055,2053,-2050,2052,2054,-2037,-2051,2055,-2052,2047,-2054,2051,-2051,-2043,-2052,-2053,-2054,1998,2054,-2051]),
]


def comma_list(values):
    return "[" + ", ".join(str(int(x)) for x in values) + "]"


def extract(root, name, filename, sha, direction):
    path = root / BASE / filename
    assert hashlib.sha256(path.read_bytes()).hexdigest() == sha
    checkpoint = torch.load(path, map_location="cpu", weights_only=True)
    words = len(checkpoint["vocab"])
    rows = checkpoint["model_state"]["in_embed.weight"].detach().cpu().numpy()[:words]
    assert rows.dtype == np.float32 and rows.shape == (16589, 64)
    assert np.isfinite(rows).all()
    raw = np.ascontiguousarray(rows, dtype="<f4")
    payload_hash = hashlib.sha256(raw.tobytes()).hexdigest()

    # frexp returns x=m*2^e with 0.5<=abs(m)<1. Every float32 has <=24
    # significand bits. This scale converts every row entry into an integer.
    _, exponents = np.frexp(rows[rows != 0])
    scale = max(0, 24 - int(exponents.min()))
    scaled = np.ldexp(rows.astype(np.float64), scale)
    assert np.abs(scaled).max() < 2**53
    integers = scaled.astype(np.int64)
    assert (integers == scaled).all()
    reconstructed = np.ldexp(integers.astype(np.float64), -scale).astype("<f4")
    assert reconstructed.tobytes() == raw.tobytes()

    # Python integer products and sums have arbitrary precision. Split into
    # blocks to avoid a single large temporary object array.
    w = np.array(direction, dtype=object)
    sums = np.zeros(64, dtype=object)
    gram = np.zeros((64,64), dtype=object)
    direct_sum = direct_squares = direct_norm_squares = 0
    for start in range(0, words, 1024):
        block = integers[start:start+1024].astype(object)
        sums += block.sum(axis=0)
        gram += block.T @ block
        y = block @ w
        direct_sum += sum(y)
        direct_squares += y @ y
        direct_norm_squares += (block * block).sum()
    assert (gram == gram.T).all()
    trace = words * gram.trace() - sums @ sums
    along = words * (w @ gram @ w) - (sums @ w)**2
    assert trace == words * direct_norm_squares - sum(x*x for x in sums)
    assert along == words * direct_squares - direct_sum**2
    denominator = (w @ w)*trace
    fraction = Fraction(along, denominator)
    print(name, "scale", scale, "tensor_sha256", payload_hash, flush=True)
    print(name, "exact projected proportion", fraction, "approximately", float(fraction), flush=True)
    diag = gram.diagonal()
    action = gram @ w
    return (f"-- {filename}\n-- checkpoint SHA-256 {sha}\n-- tensor <f4 SHA-256 {payload_hash}\n"
            f"def {name} : Stats := {{\n  n := {words}\n  scale := {scale}\n"
            f"  direction := {comma_list(direction)}\n  sums := {comma_list(sums)}\n"
            f"  gramDiagonal := {comma_list(diag)}\n  gramTimesDirection := {comma_list(action)}\n}}\n")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("archive", type=Path)
    p.add_argument("--emit", type=Path, help="write the reconstructed Lean fixture fragment")
    p.add_argument("--verify", type=Path, help="compare the fragment with this Lean module")
    args = p.parse_args()
    fixtures = "\n".join(extract(args.archive,*bank) for bank in BANKS)
    fragment = "-- BEGIN source fixture\n" + fixtures + "-- END source fixture"
    if args.emit:
        args.emit.write_text(fragment+"\n")
    if args.verify:
        assert args.verify.read_text().count(fragment) == 1, "Lean source fixture differs"
        print("Both reconstructed fixtures match the Lean file.")


if __name__ == "__main__":
    main()
