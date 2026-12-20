#!/usr/bin/env python3
"""Build and verify the demo without an Amiga.

usage: build.py                assemble egregious.s and loader.s, then compare
                               the result with the unpacked original
       build.py --previews     also write PNG previews of the graphics and the
                               music as a standard ProTracker module
       build.py --regenerate   FIRST rewrite src/, copper/, data/ and the
                               generated includes from the original executable
                               (this destroys manual changes in these files)
"""
import hashlib
import os
import subprocess
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(TOOLS)
ORIGINAL = "Kefrens-Egregious"
BUILD = "build"

TITLE = [0x000, 0xEEE, 0xDED, 0xCDC, 0xBCB, 0xABA, 0x9A9, 0x898, 0x787, 0x676, 0x565, 0x454, 0x343,
         0x232, 0x121, 0x010, 0x600, 0x007, 0xF33, 0xC00, 0x900, 0x33F, 0x00D, 0x00A, 0xFE9, 0xDB6,
         0xC84, 0xB73, 0xA62, 0x941, 0x731, 0x521]
LOGO = [0x000, 0x1C0, 0x190, 0x170, 0x160, 0x140, 0x130, 0xEEE, 0x600, 0x840, 0xA62, 0xC84, 0xEA6,
        0x9AA, 0xEE0, 0x899, 0x669, 0x558, 0x447, 0x336, 0x225, 0x224, 0x113, 0x112, 0x788, 0x677,
        0x566, 0x455, 0x344, 0x233, 0x122, 0x011]
SCROLL = [0x000, 0x3FA, 0x1D8, 0x1B7, 0x186, 0x165, 0x144, 0x122]
TEXT = [0x000, 0xAE7, 0x7C5, 0x5B4, 0x4A3, 0x394, 0x284, 0x174, 0xAAD, 0x88B, 0x77A, 0x669, 0x558,
        0xFFF, 0x447, 0x336]
IMAGES = [("title_224x234x5", 224, 5, TITLE), ("logo_288x78x5", 288, 5, LOGO),
          ("scrollfont_320x256x3", 320, 3, SCROLL), ("textfont_320x29x4", 320, 4, TEXT),
          ("greetfont_320x25x1", 320, 1, [0, 0x0F0]), ("endfont_640x16x1", 640, 1, [0, 0xFFF]),
          ("plasmapattern_320x128x4", 320, 4, None), ("bubbles", 16, 2, [0, 0x44C, 0x88F, 0xDDF])]


def tool(name, *args):
    subprocess.run([sys.executable, os.path.join(TOOLS, name), *args], cwd=ROOT, check=True)


def read(path):
    with open(os.path.join(ROOT, path), "rb") as f:
        return f.read()


def main():
    if set(sys.argv[1:]) - {"--previews", "--regenerate"}:
        raise SystemExit(__doc__)
    os.makedirs(os.path.join(ROOT, BUILD), exist_ok=True)
    reference = BUILD + "/original.bin"
    if os.path.exists(os.path.join(ROOT, ORIGINAL)):
        tool("decrunch.py", ORIGINAL, reference)
    if "--regenerate" in sys.argv:
        tool("disasm.py", reference, "10804", "tools/egregious.map", ".")
    tool("asm68k.py", "egregious.s", "--bin", "-o", "egregious.bin", "--sym", BUILD + "/egregious.sym")
    tool("asm68k.py", "loader.s", "-o", "Egregious")
    if "--previews" in sys.argv:
        import planar2png
        os.makedirs(os.path.join(ROOT, "data/preview"), exist_ok=True)
        for name, width, planes, palette in IMAGES:
            png = planar2png.convert(read("data/gfx/%s.raw" % name), width, planes, palette)
            with open(os.path.join(ROOT, "data/preview/%s.png" % name), "wb") as f:
                f.write(png)
        tool("lax2mod.py", "data/music/take-no-fab.lax", "data/music/take-no-fab.mod")
    new = read("egregious.bin")
    print("SHA-1 of egregious.bin:", hashlib.sha1(new).hexdigest())
    if os.path.exists(os.path.join(ROOT, reference)):
        same = new == read(reference)
        print("identical to the unpacked original:", "YES" if same else "NO")
        if not same:
            raise SystemExit(1)


if __name__ == "__main__":
    main()
