"""Encode the archived order-four Witten–Bell model into an LWB1 byte stream.

The format fixes the order, alphabet, integer CDF, and initial state. The first
four bytes are LWB1, followed by the original byte length (8 bytes, big endian),
the terminal rANS state (8 bytes, big endian), and the refill bytes.
"""
from argparse import ArgumentParser
from array import array
from pathlib import Path
import math

SCALE = 1 << 48
LOWER = 1 << 56


class Histogram:
    def __init__(self):
        self.counts = {}
        self.tree = {}
        self.total = 0

    def add(self, sym):
        self.counts[sym] = self.counts.get(sym, 0) + 1
        self.total += 1
        i = sym + 1
        while i <= 256:
            self.tree[i] = self.tree.get(i, 0) + 1
            i += i & -i

    def below(self, sym):
        count = 0
        while sym:
            count += self.tree.get(sym, 0)
            sym &= sym - 1
        return count


class Online:
    def __init__(self):
        self.tables = [{} for _ in range(5)]

    def contexts(self, prefix):
        rows = []
        for j, table in enumerate(self.tables):
            key = prefix[len(prefix) - j:] if j else b''
            if key not in table:
                table[key] = Histogram()
            rows.append(table[key])
        return rows


def boundary(rows, sym):
    # Use exact rational arithmetic for the original interpolated cumulative
    # probability. Reserve one of the 2^48 slots for every possible byte.
    num, den = sym, 256
    for row in rows:
        if row.total:
            u = len(row.counts)
            num = row.below(sym) * den + u * num
            den *= row.total + u
    return sym + (SCALE - 256) * num // den


def coding_ranges(data):
    model = Online()
    for i, sym in enumerate(data):
        rows = model.contexts(data[max(0, i - 4):i])
        lo = boundary(rows, sym)
        freq = boundary(rows, sym + 1) - lo
        yield lo, freq
        for row in rows:
            row.add(sym)


def encode(data):
    starts, freqs = array('Q'), array('Q')
    cost = 0.0
    for lo, freq in coding_ranges(data):
        starts.append(lo)
        freqs.append(freq)
        cost -= math.log2(freq / SCALE)
    state, tail = LOWER, bytearray()
    for lo, freq in zip(reversed(starts), reversed(freqs)):
        while state >= (LOWER // SCALE) * 256 * freq:
            tail.append(state & 255)
            state >>= 8
        state = (state // freq) * SCALE + state % freq + lo
    return b'LWB1' + len(data).to_bytes(8, 'big') + state.to_bytes(8, 'big') + tail[::-1], cost


def decode(stream):
    if len(stream) < 20 or stream[:4] != b'LWB1':
        raise ValueError('invalid LWB1 header')
    size = int.from_bytes(stream[4:12], 'big')
    state = int.from_bytes(stream[12:20], 'big')
    if not LOWER <= state < LOWER * 256:
        raise ValueError('invalid initial decoding state')
    model, out, pos = Online(), bytearray(), 20
    for _ in range(size):
        rows = model.contexts(bytes(out[-4:]))
        slot = state % SCALE
        left, right = 0, 256
        while right - left > 1:
            mid = (left + right) // 2
            if boundary(rows, mid) <= slot:
                left = mid
            else:
                right = mid
        lo = boundary(rows, left)
        freq = boundary(rows, right) - lo
        state = freq * (state // SCALE) + slot - lo
        while state < LOWER:
            if pos == len(stream):
                raise ValueError('truncated LWB1 refill')
            state = state * 256 + stream[pos]
            pos += 1
        out.append(left)
        for row in rows:
            row.add(left)
    if state != LOWER or pos != len(stream):
        raise ValueError('inconsistent LWB1 ending')
    return bytes(out)


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('operation', choices=['encode', 'decode'])
    parser.add_argument('input', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    data = args.input.read_bytes()
    if args.operation == 'encode':
        result, cost = encode(data)
        print(f'Quantized information cost: {cost:.12f} bits')
    else:
        result = decode(data)
    args.output.write_bytes(result)
    print(f'{len(data)} input bytes, {len(result)} output bytes')


if __name__ == '__main__':
    main()
