"""Compare claim 017's local-SVD entropy to the same final MPS in dense form.

Usage: python3 check_entropy17.py /path/to/claim_017_tfim_entanglement_scaling/run.py
Copies the source to a temporary directory so its import-time output setup is isolated.
"""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import shutil
import sys

import numpy as np


def measure(source, sizes=(6, 8, 12)):
    with TemporaryDirectory() as scratch:
        module_path = Path(scratch) / "run.py"
        shutil.copyfile(source, module_path)
        spec = spec_from_file_location("archived_claim_017", module_path)
        module = module_from_spec(spec)
        sys.modules[spec.name] = module
        spec.loader.exec_module(module)
        rows = []
        for n in sizes:
            mps = module.SimpleMPS.product_state_plus(n)
            params = module.TEBDParams(
                dt_list=[0.08, 0.04, 0.02], steps_per_dt=80, chi_max=128,
                svd_cutoff=1e-12,
            )
            run = module.imag_time_tebd_entanglement(mps, J=1.0, h=1.0, p=params)
            psi = mps.A[0]
            for tensor in mps.A[1:]:
                psi = np.tensordot(psi, tensor, axes=1)
            psi = psi.reshape(-1)
            psi /= np.linalg.norm(psi)
            dense = [
                module.entropy_bits_from_svals(
                    np.linalg.svd(psi.reshape(2**cut, -1), compute_uv=False)
                )
                for cut in range(1, n)
            ]
            rows.append({"N": n, "source_max_bits": run["Smax_bits"],
                         "dense_max_bits": max(dense), "source_bits": run["Sprof_bits"],
                         "dense_bits": dense})
        return rows


if __name__ == "__main__":
    print(json.dumps(measure(Path(sys.argv[1])), indent=2))
