#!/usr/bin/env python3
"""Symbolic 68000 disassembler driven by an annotation file.

The annotation file (tools/egregious.map) names every routine, variable, table
and picture of the program and tells which output file each address range goes
to.  Code is discovered by recursive descent; anything the trace reaches but the
map describes as data (or the reverse) is reported as an error, so the result
is guaranteed to be a complete and consistent description of the binary.

Map syntax (addresses in hexadecimal):
  entry A                     extra start address for the code tracer
  file A PATH | title         following output goes to PATH (included by the main file)
  sub A PATH | title          nested file, until the matching 'endsub A'
  endsub A
  equ NAME VALUE [LO HI] | c  absolute address, optionally only valid for code in LO-HI
  fields LO HI aN o=name...   names for displacements off address register aN
  word A TEXT                 source text of the data or operand word at A
  copgen LO HI                these routines write copper lists: show the registers
  noref A                     the operand of the instruction at A is not an address
  expr VALUE TEXT             write address VALUE as TEXT
  A NAME TYPE [args] | c      label; TYPE: code w sw b sb l p zero cop txt str poly bin
  # text                      block comment printed before the next label
  A ; text                    comment at the end of the line at A
  A # text                    comment line before the instruction at A

usage: disasm.py <raw binary> <load address> <map file> <output directory>
"""
import os
import re
import struct
import sys

import m68k

REG = {0x002: "DMACONR", 0x004: "VPOSR", 0x006: "VHPOSR", 0x01C: "INTENAR", 0x01E: "INTREQR",
       0x040: "BLTCON0", 0x042: "BLTCON1", 0x044: "BLTAFWM", 0x046: "BLTALWM",
       0x048: "BLTCPTH", 0x04A: "BLTCPTL", 0x04C: "BLTBPTH", 0x04E: "BLTBPTL",
       0x050: "BLTAPTH", 0x052: "BLTAPTL", 0x054: "BLTDPTH", 0x056: "BLTDPTL",
       0x058: "BLTSIZE", 0x060: "BLTCMOD", 0x062: "BLTBMOD", 0x064: "BLTAMOD",
       0x066: "BLTDMOD", 0x070: "BLTCDAT", 0x072: "BLTBDAT", 0x074: "BLTADAT",
       0x080: "COP1LCH", 0x082: "COP1LCL", 0x084: "COP2LCH", 0x086: "COP2LCL",
       0x088: "COPJMP1", 0x08A: "COPJMP2", 0x08E: "DIWSTRT", 0x090: "DIWSTOP",
       0x092: "DDFSTRT", 0x094: "DDFSTOP", 0x096: "DMACON", 0x09A: "INTENA", 0x09C: "INTREQ",
       0x100: "BPLCON0", 0x102: "BPLCON1", 0x104: "BPLCON2", 0x108: "BPL1MOD", 0x10A: "BPL2MOD"}
for _i in range(4):
    for _o, _n in ((0, "LCH"), (2, "LCL"), (4, "LEN"), (6, "PER"), (8, "VOL")):
        REG[0xA0 + 16 * _i + _o] = "AUD%d%s" % (_i, _n)
for _i in range(6):
    REG[0xE0 + 4 * _i], REG[0xE2 + 4 * _i] = "BPL%dPTH" % (_i + 1), "BPL%dPTL" % (_i + 1)
for _i in range(8):
    REG[0x120 + 4 * _i], REG[0x122 + 4 * _i] = "SPR%dPTH" % _i, "SPR%dPTL" % _i
    for _o, _n in ((0, "POS"), (2, "CTL"), (4, "DATA"), (6, "DATB")):
        REG[0x140 + 8 * _i + _o] = "SPR%d%s" % (_i, _n)
for _i in range(32):
    REG[0x180 + 2 * _i] = "COLOR%02d" % _i

DMABITS = ["AUD0", "AUD1", "AUD2", "AUD3", "DISK", "SPRITE", "BLITTER", "COPPER", "BITPLANE",
           "MASTER", "BLITTER-NASTY"]


def blit_comment(con0):
    use = "".join(c for i, c in enumerate("ABCD") if con0 >> 11 - i & 1)
    lf = con0 & 255
    name = {0xF0: "D=A", 0xFC: "D=A OR B", 0xFE: "D=A OR B OR C", 0xCA: "D=AB OR (NOT A)C",
            0x00: "D=0 (clear)", 0x5A: "D=A XOR C", 0x4A: "line, XOR", 0xC0: "D=A AND B",
            0xF2: "D=A OR (NOT B)C"}.get(lf, "minterm $%02x" % lf)
    sh = " A>>%d" % (con0 >> 12) if con0 >> 12 else ""
    return "channels %s, %s%s" % (use or "none", name, sh)


def n_tabs(name, column=16):
    """Number of tabs between a name and the given column."""
    return max(1, (column - len(name) + 7) // 8)


def reg_comment(r, v):
    """Explain an immediate value written to a custom register."""
    if r == 0x096:
        bits = [n for i, n in enumerate(DMABITS) if v >> i & 1]
        return ("enable " if v & 0x8000 else "disable ") + \
            ("all" if v & 0x7FFF == 0x7FFF else "+".join(bits))
    if r == 0x040:
        return blit_comment(v)
    if r == 0x058:
        return "%d lines x %d words" % (v >> 6 or 1024, v & 63 or 64)
    if r == 0x100:
        return "%d bitplanes" % (v >> 12 & 7)
    return None


class Map:
    """Parsed annotation file."""

    def __init__(self, path):
        self.entries, self.files, self.equ, self.fields = [], [], [], []
        self.labels, self.kind, self.block, self.inline, self.before = {}, {}, {}, {}, {}
        self.noref, self.expr, self.words = set(), {}, {}
        self.copgen = []
        pending = []
        for n, ln in enumerate(open(path), 1):
            s = ln.rstrip()
            if not s.strip() or s.startswith("//"):
                continue
            if s[0] == "#":
                pending.append(s[2:])
                continue
            body, _, note = s.partition("|")
            f, note = body.split(), note.strip()
            try:
                if f[0] == "entry":
                    self.entries.append(int(f[1], 16))
                elif f[0] in ("file", "sub", "endsub"):
                    self.files.append((int(f[1], 16), f[0], f[2] if len(f) > 2 else "", note,
                                       pending if f[0] != "endsub" else []))
                    if f[0] != "endsub":
                        pending = []
                elif f[0] == "equ":
                    lo, hi = (int(f[3], 16), int(f[4], 16)) if len(f) > 3 else (0, 1 << 32)
                    self.equ.append((int(f[2], 16), f[1], lo, hi, note))
                elif f[0] == "fields":
                    d = dict(x.split("=") for x in f[4:])
                    self.fields.append((int(f[1], 16), int(f[2], 16), int(f[3][1]),
                                        {int(k, 16): v for k, v in d.items()}))
                elif f[0] == "noref":
                    self.noref.update(int(x, 16) for x in f[1:])
                elif f[0] == "copgen":
                    self.copgen.append((int(f[1], 16), int(f[2], 16)))
                elif f[0] == "word":
                    self.words[int(f[1], 16)] = f[2]
                elif f[0] == "expr":
                    self.expr[int(f[1], 16)] = f[2]
                elif f[1] == ";":
                    self.inline[int(f[0], 16)] = s.split(";", 1)[1].strip()
                elif f[1] == "#":
                    self.before.setdefault(int(f[0], 16), []).append(s.split("#", 1)[1].strip())
                else:
                    a = int(f[0], 16)
                    if a in self.kind:
                        raise ValueError("address given twice")
                    if f[1] != "-":
                        self.labels[a] = f[1]
                    self.kind[a] = (f[2], f[3:])
                    if note:
                        self.inline[a] = note
                    if pending:
                        self.block[a] = pending
                        pending = []
            except (IndexError, ValueError) as e:
                raise SystemExit("%s:%d: %s: %s" % (path, n, e, s))
        self.equ.sort()


class Disassembler:
    def __init__(self, data, org, amap):
        self.map, self.lo, self.hi = amap, org, org + len(data)
        self.mem = bytearray(org) + data
        self.code, self.refs = {}, {}
        self.errors = []
        starts = amap.entries + [a for a, k in amap.kind.items() if k[0] == "code"]
        self.trace(starts)
        self.bounds = sorted(list(amap.kind) + [self.hi])
        for a in sorted(self.code):
            if self.region(a)[0] != "code":
                self.errors.append("code at %x is described as data" % a)
        for a in list(amap.inline) + list(amap.before):
            if a not in self.code and a not in amap.kind:
                self.errors.append("comment at %x is not at the start of an instruction" % a)
        self.name_locals()

    def trace(self, todo):
        while todo:
            a = todo.pop()
            while self.lo <= a < self.hi and a not in self.code:
                i = m68k.decode(self.mem, a)
                self.code[a] = i
                for k, (o, at) in enumerate(zip(i.ops, i.extpos)):
                    t = self.target(i, o)
                    if t is not None:
                        self.refs.setdefault(t, []).append(a)
                    if o[0] == "br" or i.op in ("jsr", "jmp") and o[0] in ("absl", "pcd"):
                        todo.append(o[1])
                if i.ends_flow:
                    break
                a += i.length

    def target(self, i, o):
        """Address in the image referenced by an operand, or None."""
        if o[0] in ("br", "pcd", "pcx", "absl") or \
                o[0] == "imm" and i.size == "l" and i.op != "moveq" and i.pc not in self.map.noref:
            if self.lo <= o[1] < self.hi:
                return o[1]
        return None

    def region(self, a):
        """(type, args, start, end) of the region containing address a."""
        import bisect
        k = bisect.bisect_right(self.bounds, a) - 1
        s = self.bounds[k]
        t, args = self.map.kind[s]
        return t, args, s, self.bounds[k + 1]

    def name_locals(self):
        """Name branch targets that only their own routine uses."""
        glob = sorted(a for a, n in self.map.labels.items() if n[0] != ".")
        import bisect
        scope = lambda a: bisect.bisect_right(glob, a)
        count = {}
        taken = {(scope(a), n) for a, n in self.map.labels.items() if n[0] == "."}
        self.local = {}
        self.waits = {}
        for a, i in self.code.items():          # btst #6,DMACONR(a6) / bne *-6
            j = self.code.get(a + i.length)
            if i.op == "btst" and i.ops[1] == ("disp", 6, 2) and i.ops[0][0] == "imm" and j and \
                    j.op == "bne" and j.ops[0][1] == a and j.size == "s" and j.pc not in self.refs:
                self.waits[a] = i.ops[0][1]
        for t in sorted(self.refs):
            if t in self.map.labels or t in self.map.expr:
                if self.map.labels.get(t, "")[:1] == "." and \
                        any(scope(s) != scope(t) for s in self.refs[t]):
                    self.errors.append("%s at %x is used outside of its routine" % (
                        self.map.labels[t], t))
                continue
            src = self.refs[t]
            if t in self.waits:
                src = [s for s in src if s != t + 6]
                if not src:
                    continue
            if t not in self.code:
                continue                        # reported or resolved as base+offset
            if any(scope(s) != scope(t) for s in src):
                self.errors.append("no name for %x, used by %s" % (t, " ".join(
                    "%x" % s for s in src)))
                self.local[t] = "L%x" % t
                continue
            g = scope(t)
            back = all(s >= t for s in src)
            kind = ".loop" if back else ".skip"
            while True:
                n = count[g, kind] = count.get((g, kind), 0) + 1
                name = kind if n == 1 else "%s%d" % (kind, n)
                if (g, name) not in taken:
                    break
            self.local[t] = name

    # -- symbols ------------------------------------------------------------------------
    def symbol(self, v, pc, exact=False):
        """Best name for address v as seen from the code at pc."""
        m = self.map
        if v in m.expr:
            return m.expr[v]
        if v in m.labels:
            return m.labels[v]
        if v in self.local:
            return self.local[v]
        if self.lo <= v < self.hi:
            for a in range(v, max(v - 10, self.lo), -1):
                if a in self.code and a < v < a + self.code[a].length:
                    n = m.labels.get(a) or self.local.get(a)
                    if n:
                        return "%s+%d" % (n, v - a)
                    self.errors.append("no name for instruction %x modified from %x" % (a, pc))
                    return None
            if exact:
                return None
            s = self.region(v)[2]
            while s not in m.labels and s > self.lo:
                s = self.region(s - 1)[2]
            if s in m.labels:
                return "%s+%d" % (m.labels[s], v - s)
            return None
        best = None
        for a, n, lo, hi, _ in m.equ:
            if a <= v and lo <= pc < hi and (a == v or not exact):
                if best is None or a > best[0] or a == best[0] and hi - lo < best[2]:
                    best = (a, n, hi - lo)
        if best and v - best[0] < 0x8000:
            return best[1] if v == best[0] else "%s+%d" % (best[1], v - best[0])
        return None

    def operand(self, i, k):
        o, at = i.ops[k], i.extpos[k]
        if o[0] == "disp":
            if o[1] == 6 and o[2] in REG and not self.field(i.pc, 6):
                return "%s(a6)" % REG[o[2]]
            f = self.field(i.pc, o[1])
            if f and o[2] in f:
                return "%s(%s)" % (f[o[2]], m68k.REGS[o[1] + 8])
        if o[0] == "imm":
            return "#" + self.immediate(i, o[1], at)
        if o[0] == "absl" and 0xDFF000 <= o[1] < 0xDFF200:
            r = o[1] & 0x1FF
            return "CUSTOM+%s" % REG[r & ~1] + ("+1" if r & 1 else "") if r else "CUSTOM"
        if o[0] == "absl" and o[1] == 0xBFE001:
            return "CIAAPRA"
        if o[0] == "absw" and o[1] == 0x6C:
            return "VEC_LEVEL3.w"

        def sym(v, kind, at_):
            if kind in ("br", "pc", "absl"):
                n = self.symbol(v, i.pc)
                if n is None:
                    self.errors.append("no symbol for %x at %x" % (v, i.pc))
                return n
            return None
        return m68k.format_operand(o, i.size, sym, at)

    def field(self, pc, reg):
        for lo, hi, r, d in self.map.fields:
            if lo <= pc < hi and r == reg:
                return d
        return None

    def generates_copper(self, i):
        return any(lo <= i.pc < hi for lo, hi in self.map.copgen) and i.ops[-1][0] in (
            "d", "post")

    def immediate(self, i, v, at):
        size, op = i.size, i.op
        if at in self.map.words:
            return self.map.words[at]
        if self.generates_copper(i) and op == "move":
            if size == "l" and REG.get(v >> 16) and v >> 16 >= 0x80:
                r, low = "%s<<16" % REG[v >> 16], v & 0xFFFF
                return "(%s)+$%04x" % (r, low) if low else r
            if size == "w" and REG.get(v) and v >= 0x80 and i.ops[-1][0] == "post":
                return REG[v]
        if size == "l" and op not in ("moveq", "andi", "btst", "bset", "ori", "eori") \
                and i.pc not in self.map.noref and 0x10000 <= v < 0x80000:
            n = self.symbol(v, i.pc)
            if n and ("+" not in n or v < 0x80000 and op in ("move", "movea", "cmp", "cmpi",
                                                              "cmpa", "lea")):
                return n
        bits = {"b": 8, "w": 16, "l": 32}.get(size, 16)
        sv = v - (1 << bits) if v >> bits - 1 else v
        if op == "moveq":
            sv = m68k.s8(v)
        dst = i.ops[-1]
        to_reg = dst[0] == "disp" and dst[1] == 6 or dst[0] == "absl" and dst[1] > 0x80000
        if op in ("and", "or", "eor", "andi", "ori", "eori") or to_reg and op != "btst":
            return "$%x" % v if v > 9 else str(v)
        if op in ("btst", "bset", "bclr", "bchg", "moveq", "addq", "subq") or \
                op[:2] in ("as", "ls", "ro"):
            return str(sv)
        if -10000 < sv < 10000 and (abs(sv) < 0x100 or sv & 0xFF or op[:3] in ("mul", "div")):
            return str(sv)
        return "$%x" % v

    # -- output ------------------------------------------------------------------------------
    def instruction(self, i):
        name = i.op
        if name in ("movea", "adda", "suba", "cmpa"):
            name = name[:-1]
        bare = i.op in ("moveq", "lea", "pea", "exg", "swap", "link") or i.op[:2] == "db" or \
            i.op[0] == "s" and i.op[1:] in m68k.CC
        if i.size and not bare:
            name += "." + i.size
        return name, ",".join(self.operand(i, k) for k in range(len(i.ops)))

    def auto_comment(self, i):
        if i.op != "move" or i.ops[0][0] != "imm":
            return None
        d, v = i.ops[1], i.ops[0][1]
        if self.generates_copper(i) and i.size == "l" and v & 0x1FFFF == 0x1FFFE:
            return "wait line %d" % (v >> 24)
        r = d[2] if d[0] == "disp" and d[1] == 6 else d[1] & 0x1FE \
            if d[0] == "absl" and d[1] >> 12 == 0xDFF else None
        if r is None or self.field(i.pc, 6):
            return None
        return reg_comment(r, v >> 16 if i.size == "l" else v)

    def emit_code(self, a, end):
        while a < end:
            i = self.code.get(a)
            if i is None:
                self.errors.append("unreachable code at %x" % a)
                self.line("", "dc.w", "$%04x" % (self.mem[a] << 8 | self.mem[a + 1]))
                a += 2
                continue
            for c in self.map.before.get(a, ()):
                self.out("* " + c if a in self.map.labels else "; " + c)
            lab = self.local.get(a)
            if lab:
                self.out(lab + ":" if lab[0] != "." else lab)
            if a in self.waits:
                self.line("", "WAITBLIT" if self.waits[a] == 6 else "WAITBLIT14", "",
                          self.map.inline.get(a))
                a += i.length + 2
                continue
            op, args = self.instruction(i)
            self.line("", op, args, self.map.inline.get(a) or self.auto_comment(i))
            a += i.length
        if a != end:
            self.errors.append("code runs over the end of its region at %x" % end)

    def line(self, label, op, args="", comment=None):
        s = label.ljust(8) if len(label) < 8 else label + "\t" if label else "\t"
        s = (label + "\t" if label else "\t") + op + ("\t" + args if args else "")
        if comment:
            width = len(s.expandtabs(8))
            s += "\t" * max(1, (48 - width + 7) // 8) + "; " + comment
        self.out(s)

    def out(self, s):
        self.stream[-1].append(s)

    def emit_data(self, kind, args, a, end):
        note = None
        mem = self.mem
        W = lambda p: mem[p] << 8 | mem[p + 1]
        L = lambda p: W(p) << 16 | W(p + 2)
        n = int(args[0]) if args and args[0].isdigit() else 8
        if kind in ("w", "sw"):
            if (end - a) & 1:
                raise SystemExit("odd word region at %x" % a)
            for p in range(a, end, 2 * n):
                v = [W(q) for q in range(p, min(p + 2 * n, end), 2)]
                f = (lambda x: str(m68k.s16(x))) if kind == "sw" else (lambda x: "$%04x" % x)
                self.line("", "dc.w", ",".join(map(f, v)), note)
        elif kind in ("b", "sb"):
            for p in range(a, end, n):
                v = mem[p:min(p + n, end)]
                f = (lambda x: str(m68k.s8(x))) if kind == "sb" else (lambda x: "$%02x" % x)
                self.line("", "dc.b", ",".join(map(f, v)), note)
        elif kind in ("l", "p"):
            for p in range(a, end, 4):
                v = L(p)
                s = self.symbol(v, p) if kind == "p" and v < 0x80000 else None
                self.line("", "dc.l", s or "$%08x" % v, note)
        elif kind == "zero":
            if any(mem[a:end]):
                raise SystemExit("region %x is not zero" % a)
            size = end - a
            if size & 1:
                self.line("", "ds.b", str(size), note)
            elif size == 2:
                self.line("", "dc.w", "0", note)
            elif size == 4:
                self.line("", "dc.l", "0", note)
            else:
                self.line("", "ds.w", str(size // 2), note)
        elif kind == "txt":
            self.text(a, end)
        elif kind == "str":                         # fixed width lines
            for p in range(a, end, n):
                self.line("", "dc.b", '"%s"' % mem[p:min(p + n, end)].decode("latin-1"))
        elif kind == "cop":
            self.copper(a, end)
        elif kind == "poly":
            self.lists(a, end, n if args else 0)
        elif kind == "bin":
            path = args[0]
            self.files[path] = bytes(mem[a:end])
            self.line("", "incbin", '"%s"' % path, "%d bytes" % (end - a))
        else:
            raise SystemExit("unknown type " + kind)

    def text(self, a, end):
        """Strings with control codes: leading codes < 32, text, trailing codes."""
        mem, p = self.mem, a
        while p < end:
            parts = []
            while p < end and 0 < mem[p] < 32:
                parts.append("$%02x" % mem[p])
                p += 1
            q = p
            while q < end and 32 <= mem[q] < 127 and q - p < 56:
                q += 1
            if q > p:
                t = mem[p:q].decode("latin-1")
                parts.append("'%s'" % t if '"' in t else '"%s"' % t)
            while q < end and (mem[q] > 126 or not mem[q]):
                parts.append("$%02x" % mem[q])
                q += 1
                if mem[q - 1] == 0xFE:
                    break
            self.line("", "dc.b", ",".join(parts))
            p = q

    def lists(self, a, end, extra):
        """Counted polygon lists: count, `extra` words, count point numbers."""
        W = lambda p: self.mem[p] << 8 | self.mem[p + 1]
        while a < end:
            n = W(a)
            if n & 0x8000 or a + 2 * (n + 1 + extra) > end:
                self.line("", "dc.w", "$%04x" % n, "end of list" if n == 0x8000 else None)
                a += 2
                continue
            v = ["%d" % W(a)] + ["$%02x" % W(a + 2 + 2 * k) for k in range(extra)]
            v += ["%d" % W(a + 2 + 2 * (extra + k)) for k in range(n)]
            for k in range(0, len(v), 16):
                self.line("", "dc.w", ",".join(v[k:k + 16]))
            a += 2 * (n + 1 + extra)

    def copper(self, a, end):
        """Copper instructions; the halves of a MOVE may carry their own label."""
        mem = self.mem
        W = lambda p: mem[p] << 8 | mem[p + 1]
        # state: are we at the first or at the second word of an instruction?
        p = a
        if self.cop_half:
            self.line("", "dc.w", self.map.words.get(p, "$%04x" % W(p)))
            p += 2
        self.cop_half = False
        while p < end:
            w = W(p)
            c = self.map.inline.get(p) if p != a else None
            if p + 2 >= end:                        # value word has a label of its own
                self.line("", "dc.w", REG.get(w, "$%04x" % w), c)
                self.cop_half = True
                return
            v = W(p + 2)
            if w & 1:
                if w == 0xFFFF and v == 0xFFFE:
                    c = c or "end of list"
                elif not v & 1 and v == 0xFFFE:
                    c = c or "wait line %d" % (w >> 8)
                self.line("", "dc.w", "$%04x,$%04x" % (w, v), c)
                p += 4
                continue
            name = REG.get(w, "$%03x" % w)
            nxt = W(p + 4) if p + 8 <= end else 0
            if name.endswith("PTH") or name.endswith("LCH"):
                if nxt == w + 2:
                    t = v << 16 | W(p + 6)
                    s = self.symbol(t, p) if 0x10000 < t < 0x80000 else None
                    if s:
                        if self.lo <= t < self.hi:
                            self.line("", "COPPTR", "%s,%s" % (name, s), c)
                        else:
                            e = "(%s)" % s if "+" in s else s
                            self.line("", "dc.w", "%s,%s>>16,%s,%s&$ffff" % (
                                name, e, REG[w + 2], e), c)
                        p += 8
                        continue
            self.line("", "dc.w", "%s,$%04x" % (name, v), c or reg_comment(w, v)
                      if w == 0x100 else c)
            p += 4

    def generate(self, outdir, main):
        self.files = {}
        self.cop_half = False
        stack = []
        marks = sorted(self.map.files, key=lambda f: (f[0], f[1] != "endsub"))
        self.stream = [[]]
        a = self.lo
        pts = sorted(set(self.map.kind) | {f[0] for f in marks})
        main_lines = []

        def close():
            path = stack.pop()
            self.files[path] = ("\n".join(self.stream.pop()) + "\n").encode("latin-1")

        def open_(path, title, notes):
            self.stream.append([])
            stack.append(path)
            bar = "*" + "-" * 70
            self.out(bar)
            self.out("* %s - %s" % (path, title))
            for x in notes:
                self.out("* " + x if x else "*")
            self.out(bar)
        for k, a in enumerate(pts):
            end = pts[k + 1] if k + 1 < len(pts) else self.hi
            for at, what, path, title, notes in marks:
                if at != a:
                    continue
                if what == "endsub":
                    close()
                elif what == "file":
                    while stack:
                        close()
                    self.stream[0].append('\tinclude\t"%s"\t; %s' % (path, title))
                    open_(path, title, notes)
                else:
                    self.out("")
                    self.line("", "include", '"%s"' % path)
                    open_(path, title, notes)
            if a not in self.map.kind:
                kind, args, s, _ = self.region(a)
            else:
                kind, args = self.map.kind[a]
                if a in self.map.block:
                    self.out("")
                    self.out("*" + "-" * 70)
                    for x in self.map.block[a]:
                        self.out("* " + x if x else "*")
                    self.out("*" + "-" * 70)
                elif kind == "code":
                    self.out("")
                if a in self.map.labels:
                    n = self.map.labels[a]
                    c = self.map.inline.get(a)
                    s = n + ":"
                    if c and kind != "code":
                        s += "\t" * max(1, (48 - len(s) + 7) // 8) + "; " + c
                    self.out(s)
            if kind == "code":
                self.cop_half = False
                # a comment on a labelled instruction belongs to the instruction
                self.emit_code(a, end)
            else:
                self.emit_data(kind, args, a, end)
        while stack:
            close()
        self.main = self.stream[0]
        for path, data in self.files.items():
            p = os.path.join(outdir, path)
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p, "wb") as f:
                f.write(data)

    def memory_map(self):
        """Text of the include file that names the absolute work buffers."""
        o = []
        last = None
        for a, n, lo, hi, note in self.map.equ:
            if n == last:
                continue
            last = n
            s = "%s\tequ\t%s" % (n + "\t" * (n_tabs(n) - 1), "ORIGIN-4" if n == "StackTop" else "$%05x" % a)
            if note:
                s += "\t" * max(1, (40 - len(s.expandtabs(8)) + 7) // 8) + "; " + note
            o.append(s)
        return o


def main():
    if len(sys.argv) != 5:
        raise SystemExit(__doc__)
    data = open(sys.argv[1], "rb").read()
    org = int(sys.argv[2].replace("$", ""), 16)
    d = Disassembler(data, org, Map(sys.argv[3]))
    out = sys.argv[4]
    d.generate(out, None)
    os.makedirs(os.path.join(out, "include"), exist_ok=True)
    with open(os.path.join(out, "include/custom.i"), "w") as f:
        f.write("*" + "-" * 70 + "\n* Custom chip registers (offsets from $dff000) and "
                "other hardware\n*" + "-" * 70 + "\n")
        f.write("CUSTOM\t\tequ\t$dff000\nCIAAPRA\t\tequ\t$bfe001\t\t; bit 6 = left mouse button, "
                "bit 1 = power LED/filter\nVEC_LEVEL3\tequ\t$6c\t\t; level 3 autovector (VBL, "
                "copper, blitter)\n\n")
        for r, n in sorted(REG.items()):
            f.write("%s\tequ\t$%03x\n" % (n + "\t" * (n_tabs(n) - 1), r))
        f.write("\n* Audio channel registers relative to AUDxLC, and the state of a channel\n"
                "* of the replay routine\n")
        for _, _, _, names in d.map.fields[::-1]:
            for o, n in sorted(names.items()):
                f.write("%s\t%sequ\t%d\n" % (n, "\t" if len(n) < 8 else "", o))
    with open(os.path.join(out, "include/memory.i"), "w") as f:
        f.write("*" + "-" * 70 + "\n* Work buffers.  They are NOT part of the program: the demo "
                "simply uses\n* all the chip memory above its own image, at fixed addresses, and "
                "every\n* part recycles the buffers of the previous one.\n*" + "-" * 70 + "\n")
        f.write("\n".join(d.memory_map()) + "\n")
    with open(os.path.join(out, "include/parts.i"), "w") as f:
        f.write("*" + "-" * 70 + "\n* The pieces of the demo, in their original memory order.  "
                "The order must\n* be kept if a byte exact rebuild is wanted.\n*" + "-" * 70 + "\n")
        f.write("\n".join(d.main) + "\n")
    for e in sorted(set(d.errors)):
        print(e)
    print("%d instructions, %d labels, %d files, %d problems" % (
        len(d.code), len(d.map.labels) + len(d.local), len(d.files), len(set(d.errors))))
    return 1 if d.errors else 0


if __name__ == "__main__":
    sys.exit(main())
