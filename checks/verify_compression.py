"""Replay the K=4 audit. Run after 'lake build decodeLwb'.

Pass the ALL LIVNIUM directory as the sole argument. The archived source
extracts the exact corpus and supplies the original floating-point score.
"""
from argparse import ArgumentParser
import bz2
import gzip
import hashlib
import importlib.util
import lzma
import math
from pathlib import Path
import random
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
from compression_roundtrip import SCALE, coding_ranges, encode, decode

project = Path(__file__).resolve().parents[1]
stream_path = project / 'compression/snli-dev-k4.lwb'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def require(ok, explanation):
    if not ok:
        raise ValueError(explanation)


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    root = parser.parse_args().archive
    script = root / 'test/rung2_honest_compression.py'
    jsonl = root / 'LIVNIUM/DATABANK/by-original-location/test/data/snli_1.0_dev.jsonl'
    require(sha(script.read_bytes()) == '28d743b45eae1ec9ad0f309e1d2d5bd6788e410a404b654b63a4752219d303d2', 'changed source script')
    require(sha(jsonl.read_bytes()) == '9c03faff70182ef086ebfeed2cffbabb5fcc6a84a8b3314decbbb5b01f07f4bf', 'changed input JSONL')
    spec = importlib.util.spec_from_file_location('archived_rung2', script)
    source = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(source)
    data = source.load_hypotheses(jsonl, 600_000)
    bits, per_byte, _ = source.adaptive_bits(data, 4)
    # The reserved slots change each probability by (1-256*p)/SCALE.
    # Differencing two floored cumulative boundaries adds less than 1/SCALE.
    max_error = max(abs(freq/SCALE - 2**(-length)) for (_, freq), length
                    in zip(coding_ranges(data), per_byte, strict=True))
    require(max_error <= 256/SCALE + 2e-15, 'probability mismatch with archived scorer')
    print(f'All {len(data)} symbol probabilities compared with the archive, maximum absolute error {max_error:.4g}')
    require(sha(data) == 'b932bd2036fd9cf324ad44a4655ab16e7b72eaefbd4689e4c5ba3a6bd82a1588', 'unexpected extracted bytes')
    reference = stream_path.read_bytes()
    require(sha(reference) == '8a4610badeb712dce0dc8327f59db4a13b416be4747cacb7a3172bbc184269cc', 'changed saved stream')
    rng = random.Random(42)
    fixtures = [b'', *(bytes([i]) for i in range(256)), bytes(range(256)),
                bytes(range(255, -1, -1)), b'\xff\x00\x80', b'a' * 8192, rng.randbytes(8192)]
    with tempfile.TemporaryDirectory() as temp:
        encoded = Path(temp) / 'stream.lwb'
        decoded = Path(temp) / 'restored.bin'
        exe = project / '.lake/build/bin/decodeLwb'
        for i, original in enumerate([data, *fixtures]):
            stream, quantized = encode(original)
            if i == 0:
                require(stream == reference, 're-encoding differs from saved stream')
                print(f'archive {bits:.12f} ideal bits, ceil(bytes)={math.ceil(bits/8)}')
                print(f'LWB1 {len(stream)} bytes, quantized ideal {quantized:.12f} bits')
            require(decode(stream) == original, f'Python decoder mismatch on case {i}')
            encoded.write_bytes(stream)
            subprocess.run([str(exe), str(encoded), str(decoded)], check=True, stdout=subprocess.DEVNULL)
            result = decoded.read_bytes()
            require(result == original, f'Lean decoder mismatch on case {i}')
            if i == 0:
                print(f'Compared {len(result)} original and restored bytes, zero differences, SHA-256 {sha(result)}')
        for malformed in (reference[:10], encode(b'A')[0][:-1], encode(b'')[0] + b'X'):
            encoded.write_bytes(malformed)
            try:
                decode(malformed)
            except ValueError:
                pass
            else:
                raise ValueError('Python decoder accepted malformed fixture')
            run = subprocess.run([str(exe), str(encoded), str(decoded)], capture_output=True)
            require(run.returncode != 0, 'Lean decoder accepted malformed fixture')
    print(f'{len(fixtures)} additional binary fixtures passed both decoders, 3 malformed fixtures rejected')
    for name, compress, decompress in [('gzip -9', lambda x: gzip.compress(x, 9, mtime=0), gzip.decompress),
                                      ('bzip2 -9', bz2.compress, bz2.decompress), ('LZMA/XZ', lzma.compress, lzma.decompress)]:
        stream = compress(data)
        require(decompress(stream) == data, f'{name} mismatch')
        print(f'{name}: {len(stream)} bytes, zero differences')


if __name__ == '__main__':
    main()
