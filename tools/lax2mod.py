#!/usr/bin/env python3
"""Convert the packed module of Laxity's tracker to a standard ProTracker one.

The file looks like an "M.K." module, but the rows are packed: 3 bytes per
note instead of 4, i.e. 768 instead of 1024 bytes per pattern.

  byte 0   iinnnnnn    i = instrument bits 5-4, n = note 1-36 (0 = none)
  byte 1   iiiicccc    i = instrument bits 3-0, c = effect command
  byte 2   pppppppp    effect parameter

The period comes from a table in the replay routine, so the conversion back to
the 4 byte format loses nothing.

usage: lax2mod.py <packed module> <output.mod>
"""
import sys

PERIODS = [0, 856, 808, 762, 720, 678, 640, 604, 570, 538, 508, 480, 453,
           428, 404, 381, 360, 339, 320, 302, 285, 269, 254, 240, 226,
           214, 202, 190, 180, 170, 160, 151, 143, 135, 127, 120, 113]
HEADER = 0x43C


def convert(d):
    if d[0x438:0x43C] != b"M.K.":
        raise SystemExit("not a module")
    patterns = max(d[0x3B8:0x438]) + 1
    end = HEADER + patterns * 768
    out = bytearray(d[:HEADER])
    for p in range(HEADER, end, 3):
        a, b, param = d[p:p + 3]
        ins, period = (a >> 6) << 4 | b >> 4, PERIODS[a & 63]
        out += bytes((ins & 0xF0 | period >> 8, period & 255, (ins & 15) << 4 | b & 15, param))
    size = sum(int.from_bytes(d[0x2A + 30 * k:0x2C + 30 * k], "big") * 2 for k in range(31))
    if end + size > len(d):
        raise SystemExit("truncated module")
    return bytes(out + d[end:end + size]), patterns, len(d) - end - size


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    mod, n, rest = convert(open(sys.argv[1], "rb").read())
    open(sys.argv[2], "wb").write(mod)
    print("%d patterns, %d bytes, %d bytes left over" % (n, len(mod), rest))
