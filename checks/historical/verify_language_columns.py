"""Verify SHA-256 and row correspondence for the language audit's Lean fixture.

Usage:
  python3 verify_language_columns.py Livnium/HistoricalLanguageNextScores.lean
  python3 verify_language_columns.py Livnium/HistoricalLanguageNextScores.lean --compare-rows /path/to/native-json-columns

An optional rows directory can contain a subset of the outputs from a native
replay. File names use the column labels printed in the Lean source plus .json.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path

COLUMN = re.compile(
    r"^-- (?P<label>[^:\n]+): (?P<count>\d+) rows, sha256 (?P<tag>[a-f0-9]{64})\n"
    r"private def \w+ : Planes := ⟨0x(?P<low>[a-f0-9]+), 0x(?P<high>[a-f0-9]+)⟩$",
    re.MULTILINE,
)

def verify(fixture: Path, compare_rows: Path | None) -> None:
    source = fixture.read_text()
    columns = list(COLUMN.finditer(source))
    if len(columns) != 47 or len({m['label'] for m in columns}) != len(columns):
        raise ValueError('Expected all 47 distinct tagged prediction columns')
    matched = 0
    for match in columns:
        label = match['label']
        n = int(match['count'])
        low, high = int(match['low'], 16), int(match['high'], 16)
        if low >> n or high >> n or low & high:
            raise ValueError(f'{label} has invalid class bits')
        decoded = bytes(((low >> i) & 1) + 2 * ((high >> i) & 1) for i in range(n))
        if hashlib.sha256(decoded).hexdigest() != match['tag']:
            raise ValueError(f'{label} does not match its SHA-256')
        if compare_rows is not None:
            ref = compare_rows / (label + '.json')
            if ref.is_file():
                expected = json.loads(ref.read_text())
                if len(expected) != n or bytes(expected) != decoded:
                    raise ValueError(f'{label} does not match native output {ref}')
                matched += 1
    if compare_rows is not None and matched == 0:
        raise ValueError('No matching native JSON columns were found')
    print(f'{len(columns)} columns verified. Native columns compared: {matched}.')

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('fixture', type=Path)
    parser.add_argument('--compare-rows', type=Path)
    args = parser.parse_args()
    verify(args.fixture, args.compare_rows)
