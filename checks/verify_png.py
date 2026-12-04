"""Replay both PNG modes. Run: python3 checks/verify_png.py "/path/to/ALL LIVNIUM".

Exact encoder-output baselines were recorded with Pillow 12.0.0, zlib-ng 1.3.1,
and NumPy 2.3.4. The script also compares the decoded RGBA bytes directly.
"""
from argparse import ArgumentParser
from hashlib import sha256
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

import numpy as np
from PIL import Image, __version__ as pillow_version, features


# Each entry records PNG bytes, PNG SHA-256, RGBA SHA-256, and changed pixel count.
FIXTURE_RGBA = "e0b8f3a91e53b2aee7be9493043f0d54efa0b1d7bfa018ea8f192295a7229836"
LOGO_RGBA = "36461eb877f1473d807ad15b9d584923c1c9e8d0fc1687e0f66506ef98fa86fd"
EXPECTED = {
    "two.png": (77, "1e91935e113b11758ec3ad2c3511ee09eaae6d331dc781a8e477f186219930ff", FIXTURE_RGBA, 0),
    "two_lossless.png": (74, "5d9425b24852ce3ded5cbd6a1d078a3963720ab3a2e6329dd36f9cb5c0e44831", FIXTURE_RGBA, 0),
    "two_lossy_c1.png": (95, "ad30def352dbb8d6742d24c793faa25d94805ba559f4533a728ab5bd4fd159cc",
                        "b978f97a664cc8fae883c8185c0e72e4c16c3be1fb8901b5306b20fdb24a34b4", 1),
    "logo.png": (443773, "2c2df9d2d9e951282aea93143c133f0d8216014f8b4167ead131d9ac2920ce47", LOGO_RGBA, 0),
    "logo_lossless.png": (382393, "382c8a6f6ba26f5d27bbd47ac0ff539d798639ada90f79d7a93fe52ee412ca8b",
                          LOGO_RGBA, 0),
    "logo_lossy_c64.png": (47462, "f447eda196da70324e4f6299c6470363cf7f2574cabb761e452d9851f99e5cd4",
                           "1a042b1559bf4692cbef9165820656f177c834dddab04b315e62033f3abebf2c", 1008931),
}


def first_difference(before, after):
    for index, (left, right) in enumerate(zip(before, after)):
        if left != right:
            return f"offset {index}, 0x{left:02x} -> 0x{right:02x}"
    return "none" if len(before) == len(after) else f"offset {min(len(before), len(after))}, end of shorter stream"


def pixels(path):
    with Image.open(path) as image:
        return np.asarray(image.convert("RGBA"))


def compare(source, result, source_file, source_pixels):
    result_file, result_pixels = result.read_bytes(), pixels(result)
    if source_pixels.shape != result_pixels.shape:
        raise ValueError(f"{result.name} dimensions changed: {source_pixels.shape} -> {result_pixels.shape}")
    changed = source_pixels != result_pixels
    changed_pixels = np.any(changed, axis=2)
    count = int(changed_pixels.sum())
    print(f"{source.name} -> {result.name}: PNG {len(source_file)} -> {len(result_file)} bytes, "
          f"first file difference {first_difference(source_file, result_file)}")
    print(f"  RGBA {int(changed.sum())}/{changed.size} bytes differ; {count}/{changed_pixels.size} pixels differ")
    if count:
        y, x = np.unravel_index(changed_pixels.argmax(), changed_pixels.shape)
        print(f"  first changed pixel ({x},{y}): {source_pixels[y,x].tolist()} -> {result_pixels[y,x].tolist()}")
    observed = len(result_file), sha256(result_file).hexdigest(), sha256(result_pixels.tobytes()).hexdigest(), count
    if observed != EXPECTED[result.name]:
        raise ValueError(f"Baseline mismatch for {result.name}\nexpected {EXPECTED[result.name]}\nobserved {observed}")


def replay(tool, source, colors, directory):
    original, rgba = source.read_bytes(), pixels(source)
    compare(source, source, original, rgba)
    for mode, suffix in [("lossless", "lossless"), ("lossy", f"lossy_c{colors}")]:
        command = [sys.executable, str(tool), "--in", str(source), "--out-dir", str(directory), "--mode", mode]
        if colors != 64 and mode == "lossy":
            command.extend(["--colors", str(colors)])
        result = subprocess.run(command, check=True, text=True, stdout=subprocess.PIPE)
        compare(source, directory / f"{source.stem}_{suffix}.png", original, rgba)
        for line in result.stdout.splitlines():
            if line.startswith(("ratio:", "PSNR")):
                print(f"  {line}")


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="ALL LIVNIUM root")
    archive = parser.parse_args().archive.resolve()
    tool = archive / "test/lab/tools/png_compress/png_compress.py"
    print(f"Pillow {pillow_version}, zlib {features.version('zlib')}, NumPy {np.__version__}")
    with TemporaryDirectory(prefix="livnium-png-") as scratch:
        directory = Path(scratch)
        fixture = directory / "two.png"
        Image.frombytes("RGBA", (2, 1), bytes.fromhex("ff0000ff0000ffff")).save(fixture, compress_level=0)
        replay(tool, fixture, 1, directory)
        replay(tool, archive / "livgpt/assets/logo.png", 64, directory)
    print("All PNG and RGBA baselines matched.")


if __name__ == "__main__":
    main()
