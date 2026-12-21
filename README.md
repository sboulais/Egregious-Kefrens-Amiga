# EGREGIOUS by KEFRENS: reconstructed source code

Amiga 500 demo, released at the Anarchy/Silents/Crystal party, X-mas 1991, Denmark.

| | |
|---|---|
| Coding | Laxity |
| Additional coding (pyramid bobs) | Vention |
| Graphics | R.W.O |
| Music | S.L.L |

![All the parts of the demo](docs/screenshots.png)

This repository contains a commented 68000 source of the complete demo, in
Devpac syntax, and all its data in separate files. It was rebuilt from the
released executable `Kefrens-Egregious`. Labels and comments are new; the
instructions and data are the original ones: **the source assembles to exactly
the 297,222 bytes of the unpacked original**.

All rights to the demo, its graphics and its music belong to their authors.

## Contents

1. [Building](#building)
2. [What was verified, and what was not](#what-was-verified-and-what-was-not)
3. [Files](#files)
4. [Technical overview](#technical-overview)
5. [The parts and their tricks](#the-parts-and-their-tricks)
6. [General tricks of the time](#general-tricks-of-the-time)
7. [Curiosities and bugs](#curiosities-and-bugs)
8. [The Python tools](#the-python-tools)

## Building

### On the Amiga, with Devpac

1. Make the directory of `egregious.s` the current one: all the `include` and
   `incbin` paths are relative to it.
2. Assemble `egregious.s` to disk as `egregious.bin`.
3. Assemble `loader.s` to disk as an executable, `Egregious`.
4. Start `Egregious` from the CLI. The demo never returns: reset afterwards.

Why two steps? The program is absolute (`org $10804`): copper lists contain
fixed addresses and it uses the memory above itself without allocating it.
`loader.s` does the job of the cruncher stub of the release: it copies the image
to `$10804`, wherever AmigaDOS loaded it, and jumps to it. It accepts
`egregious.bin` as a raw binary or with a one-hunk AmigaDOS header (32 bytes,
skipped), so the output format chosen in the assembler should not matter.
It also waits for the blitter of the system and sets the blitter masks to
`$ffff`, which the demo takes for granted (see
[Curiosities and bugs](#curiosities-and-bugs)). Without this, the original
release and the rebuilt program both show a black screen with garbage after the
title picture under WinUAE.

`opt o-` disables the optimiser. Leave it there to get the original bytes back.

### On a PC, with vasm

[vasm](http://sun.hasenbraten.de/vasm/) with the Motorola syntax module, from
the directory of `egregious.s`, in this order (the loader includes
`egregious.bin`):

    vasmm68k_mot -devpac -m68000 -Fbin -o egregious.bin egregious.s
    vasmm68k_mot -devpac -m68000 -Fhunkexe -nosym -o Egregious loader.s

`-devpac` switches vasm to Devpac compatibility, which also turns off all its
optimisations: keep it to get the original bytes. `build.sh` runs the second
command only, so `egregious.bin` must already be there.

### On a PC, with the Python tools

Python 3.10 or newer, no other package needed:

    python3 tools/build.py               # assemble, compare with the original
    python3 tools/build.py --previews    # + PNG pictures and ProTracker module
    python3 tools/amiga.py Egregious --frames 3000 --every 100 --shot shots

### Changing the demo

Every address in the code, the copper lists and the tables is symbolic, so the
program can be modified. It ends exactly where its first work buffer begins
(`ScrollBuffer`, `$5910a`). If you add something, lower `ORIGIN` in
`egregious.s` and `DEST` in `loader.s` by the same amount (and `ENTRY`, if
`Start` has moved relative to the beginning); the source stops with an error if
you forget. Changed timing also changes everything that is random.

## What was verified, and what was not

Verified:

* The decruncher reproduces the checksum stored in the packed file.
* `egregious.s`, assembled with `tools/asm68k.py`, is byte for byte identical
  to the unpacked original (SHA-1 `dd13c3932bc7bd4c126432b03f9caa0821f8338b`).
* The complete demo runs in `tools/amiga.py` up to the end part, both as the
  original packed file and as the rebuilt `Egregious`. The pictures of the two
  are identical for more than 2,200 consecutive frames, until the first random
  element (the bubbles) appears.
* `egregious.s`, assembled with vasm (`-devpac -Fbin`), gives the same 297,222
  bytes, and `loader.s` the same `Egregious` as `tools/asm68k.py`.
* The rebuilt `Egregious`, with the loader that sets the blitter masks, runs
  correctly in WinUAE, music included.
* A version assembled for `$10000` instead of `$10804` runs as well. 385 of 400
  sampled pictures are the same as the original's; the other 15 were taken
  during the one-pixel plasma and differ by a few stray pixels in one line. So
  no hard-coded address is left in the sources.

**Not verified:**

* **The sources have not been assembled with a real copy of Devpac.**
  `tools/asm68k.py` implements the Devpac syntax used here, including, from
  memory, its operator precedence (shifts before logic before `*` `/` before
  `+` `-`), but it is not Devpac. If GenAm rejects a line, expect a matter of
  syntax, not of contents.
* Nothing was run on a real Amiga.
* The ProTracker module made by `tools/lax2mod.py` is checked for structure
  only; it was not played.

The original symbol names and comments are lost; all names here are inventions
based on what the code does.

## Files

| Path | Contents |
|---|---|
| `egregious.s` | main file: options, `org`, includes |
| `loader.s` | makes a program that can be started from AmigaDOS |
| `include/custom.i` | custom chip registers, fields of a replay channel |
| `include/memory.i` | fixed work buffers above the program |
| `include/macros.i` | blitter wait, copper pointer |
| `include/parts.i` | all the pieces in memory order |
| `src/*.s` | code, one file per part, and `data.s` |
| `copper/*.s` | copper lists, one file per screen |
| `data/gfx/*.raw` | bitplanes, row-interleaved; `name_WIDTHxHEIGHTxPLANES` |
| `data/music/take-no-fab.lax` | the module as used by the demo |
| `data/music/take-no-fab.mod` | the same, converted to standard ProTracker |
| `data/objects/*.s` | vector objects, vector font, colour ramps |
| `data/tables/*` | sine tables, paths, plasma parameters |
| `data/texts/*.s` | text pages, scroller, greetings, end part |
| `data/preview/*.png` | the graphics as PNG, for information only |
| `tools/` | Python tools, see below |

`build/`, `egregious.bin` and `Egregious` are produced by the build.

## Technical overview

Target: A500, 68000 at 7.09 MHz, OCS, PAL, 512 KB of chip memory for the demo.

The end text gives the sizes: source 142 KB, code 40 KB, graphics 104 KB, music
146 KB. It was written with ASM-One V1.02 and packed with ByteKiller to 232 KB.

### Memory map

| Address | Use |
|---|---|
| `$00000` | vectors; only the level 3 vector (`$6c`) is changed |
| up to `$10800` | stack, growing downwards |
| `$10804` | music module |
| `$3445e` | code, entry point |
| `$39ba6` | objects, copper lists, texts, tables |
| `$3df50` | fonts, sines, pictures |
| `$5910a` | work memory: scroller, bubble sprites |
| `$5a600`-`$6ffff` | frame buffers, generated copper lists, lists |
| `$70000`-`$7ffff` | screens |

The work memory is recycled by every part (`include/memory.i`). This is why each
part starts by showing an empty copper list (`CopBlank`), then clears and fills
its memory, then shows its own list.

### One frame

* The **vertical blank interrupt** (`VblankIrq`, `src/main.s`) runs everything
  permanent: bubbles, bottom scroller, its reflection, music. It also counts
  frames.
* The **main program** is a list of `bsr`: each part runs its own loop,
  synchronised with `WaitVblank`.
* The **copper** builds the screen from a chain of three lists:

```
  (system "copinit")  COP1LC, never changed by the demo
        |  COPJMP2
        v
  CopMain             logo 288x78 in 32 colours, upper bar, sprite pointers
        |  COP2LC = list of the current part, COPJMP2
        v
  CopStarbox, ...     middle window, 132 lines; or a list generated in RAM
        |  COP2LC = CopLower, COPJMP2
        v
  CopLower            lower bar, scroller, reflection; COP2LC = CopMain
```

To change the effect, `SetPartCopper` just writes two words into `CopMain`. The
logo and the scroller are never disturbed, and no part needs to know them.

The demo never writes `COP1LC`. At the top of the frame the copper starts with
the list that Kickstart left there, and that one ends with a jump to `COP2LC`.

### Music

The module is in "Laxity's own" format. It looks like a ProTracker module, but
every note takes 3 bytes instead of 4:

    byte 0  iinnnnnn    n = note 1-36, i = instrument (bits 5-4)
    byte 1  iiiicccc    i = instrument (bits 3-0), c = effect command
    byte 2  pppppppp    parameter

The period is looked up in a table. A pattern shrinks from 1024 to 768 bytes,
and other players cannot use the file, which the sample names tell with joy:
*"who do you think you are, since you think you can steal this soundtrack?!?!"*
`tools/lax2mod.py` undoes it.

## The parts and their tricks

### Credits: filled vector names (`src/credits.s`)

Each name is a flat object with up to 76 points.

* Edges are drawn by the **blitter line mode** in XOR with one pixel per line
  (`SING`). Then a single descending blit with **exclusive fill** fills
  everything between pairs of edges. Holes in letters come for free.
* When an edge leaves the screen on the right, the fill would lose its closing
  pixel and run through the line. `ClipDrawLine` toggles one byte per line in
  `EdgeFlags`, and a closing pixel is set in the last column where needed.
* Only the **bounding box** of the previous picture is cleared, and only the one
  of the new picture is filled.
* Only one colour is used: it is picked from a ramp according to the distance of
  two points of the object, and reads as depth shading.

### Opening of the main screen (`OpenMainScreen`)

Falling bar: the `WAIT` positions in the copper list are moved. Logo: the
display window start (`DIWSTRT`) moves up and uncovers a picture that is already
in place. Flashes: complete copper lists played like an animation.

### Text pages with bubbles (`src/main.s`, `src/bubbles.s`)

* **77 bubbles with 4 sprite channels**: 9 large, 12 medium, 23 small and 33 tiny
  ones. One sprite DMA list holds many images below each other, at a constant
  distance, and the hardware reloads position and data by itself. Moving up
  means decrementing the vertical positions. When the top one leaves, only
  x positions have to be copied by one slot. Each layer has its own speed:
  parallax.
* **Dissolving letters**: each letter is blitted four times, `D = letter AND
  mask`, through masks with more and more pixels, one per frame.
* The colours of each layer fade separately to new palettes (`FadeStep`: each
  4-bit component moves by one towards its target).

### Vector scroller (`src/vectorscroll.s`)

The letters are polygons lying on a plane, in perspective, filled with the
blitter. The drawing has **one bitplane, but the copper displays it four times**,
each time 3 lines lower and with a darker shade. The thickness of the letters
costs no CPU time at all.

### Starbox (`src/starbox.s`)

A cube made of moving stars. Only the visible faces are plotted, hidden faces are
found with the cross product of the projected edges. Only 2 x 26 coordinate pairs
exist: the same ones serve as (x,y), (x,z) and (y,z) on all six faces, which
makes the "300 dots". The two sets move at two speeds in two bitplanes. Each
visible dot goes through a full rotation (12 `muls`, 2 `divs`). The loop measures
its own duration and waits for a second frame only if it was fast enough.

### One-pixel plasma (`src/plasma.s`)

A 4-bitplane pattern of 128 rows lies in memory. **In each of the 132 lines the
copper reloads all four bitplane pointers and 15 colours**. So every line can
show any row, and the vertical movement is stepless (the "one-pixel" of the
text) without moving graphics.

* Row = sum of two sines, taken from a table with the offsets precalculated.
* The colours are copied **by the blitter into the copper list**: one vertical
  strip of a 180-colour rainbow per colour register, each with another phase.
* The row table gets stretched by a sine: the plasma closes and turns over.

### Filled cube with objects on its faces (`src/cube.s`)

*"This routine is seen before, but not in 1 frame!"* On one face sits a rotating
cube, on the opposite one a rotating pyramid.

* The small object is rotated and projected to 2D. This **projected result is
  used as a set of points on the plane of the face** and goes through the
  rotation of the big cube again: a perspective picture on a moving wall.
* Interleaved bitplanes: 3 planes are cleared and filled with one blit.
* Faces are drawn only into the planes that make up their colour; inner objects
  only if their face is visible. As they are never visible together, they share
  the same colour registers, which are swapped in the copper list.

### Sine ribbons (`src/ribbons.s`)

Eight sine curves, one dot per line each, are set with `bchg` into an empty
plane. A blitter **inclusive fill** copies them, filled, into a second plane: the
outline and the filling are separate planes and can have separate colours. The
code unrolls the eight dots. `COLOR03` changes in every line and scrolls.

### Light sourced rubber cube (`src/rubber.s`)

An ordinary filled cube, but the last **31 frames stay in memory**. The screen is
split into bands of 4 lines, and each band shows an older frame than its
neighbour. At the top you still see the cube as it was 30 drawings ago: rotation
becomes bending. Every frame the copper pointers are just moved one band
up, with their colours, so that the light stays right too.

* Rotation with a matrix: 9 multiplications per point.
* Normals are rotated too. Brightness is the scalar product with the direction of
  the lamp, normalised with an integer square root (two Newton steps).
* The 31 buffers have 1 plane pair of 134 lines and fill the memory completely:
  they are placed in three blocks around other things.

### Transparent pyramid bobs (`src/pyramids.s`, by Vention)

Ten filled, transparent vector pyramids in 4 bitplanes at 25 Hz, says the text.
**Only one is calculated.** It is drawn into a small buffer, then copied ten times
as a bob through a mask.

* Five bobs go to planes 1-2 and five to planes 3-4. The palette contains the
  mixed colours: overlapping pyramids look transparent.
* Old lines are not cleared but **drawn again with XOR**, from a list of ready
  made register values.
* An edge shared by two visible faces of the same plane would cancel itself:
  duplicates are searched in the list and marked.
* **Self-modifying code**: the sines of the angles are written into the operands
  of the `muls #x,dn` instructions. An immediate is much faster than memory and
  leaves the registers free.
* Phase 1 places the bobs on a rotating 3D object, phase 2 on sine paths.

### Title picture on a wave (`src/wavepicture.s`)

Brute force: the 68000 reads each of the 52,416 pixels, moves it by a sine,
projects it and writes five bitplanes. No double buffer: you can watch it work.

### Greetings (`src/greetings.s`)

The "Star Wars" perspective with one bitplane and very little work.

* The text scrolls in memory by one line per step. Each step, the lines are
  **squeezed by one pixel** on both sides. As a line moves up, it gets squeezed
  again and again: the trapezium accumulates by itself.
* The squeeze is made with the 1-pixel shift of the blitter and first/last word
  masks, left half to the right, right half to the left.
* Vertical perspective is the copper's work: in each line, `BPL1PT` points to
  a row found with a sine.
* Second plane = the same memory, one line before, in a darker green: shadow.

### RGB plasma (`src/rgbplasma.s`)

47 x 130 blocks in 4096 colours, no bitplane graphics.

* Changing a colour with the copper takes 8 pixels. If `COLOR00` is changed while
  it is displayed, the blocks have hard limits given by the copper. Here the
  bitplane shows the fixed pattern `$ff00`, so `COLOR01` and `COLOR00` are
  displayed in turn, and **the copper always loads the one that is hidden**.
* The **blitter calculates the colours and writes them into the copper list**.
  All its sources point to the same ramp, whose values use only the red digit.
  With `D = A OR B OR C`, A shifted by 8 gives blue, B shifted by 4 gives green
  and C gives red: three independent plasmas, mixed in one blit per column.
* The speed of the sines is written into the code for each of the five
  parameter sets (self-modifying code again).
* Each line is shifted by a sine: 4-pixel steps by changing the `WAIT`, the rest
  with `BPLCON1`. Four sprites, armed by writing their data registers and never
  given DMA, hide the frayed edges.
* The left mouse button switches to the next set.

### Plotter and end text (`src/endpart.s`)

The dots are a **chaos game**: from any point, go half way to a randomly chosen
corner of a triangle, plot, repeat 3,500 times per frame. The Sierpinski triangle
appears by itself. Two corners accelerate away, and the triangle unfolds. The
increments are kept inside the instructions.

Three buffers: one is displayed, the CPU draws in the second, the blitter clears
the third. The displayed one is shown in two bitplanes, the second copy moved by
one pixel and one line (`BPLCON1`, pointer + 40): each dot becomes a small glowing
blot for free. Texts are printed at a random height by the interrupt.

## General tricks of the time

* **Scroller reflection**: the water below the scroller is no copy. The copper
  sets a new modulo in every line. A negative one makes the display go *back*
  one or two lines, so the text appears upside down. Rotating the list of modulos
  makes it ripple (`RippleReflection`).
* **Scrolling with the blitter** uses a right shift by 14 and a start one word
  further: 2 pixels to the left.
* **Random numbers** are taken from the raster position `VHPOSR` and mixed with a
  seed. Bubbles, stars and fractal are different on each run. It works because
  the duration of a `muls` depends on the data.
* **Sines** are tables with 1024 entries plus 256 more, so that the cosine is the
  same table with an offset and no wrap-around.
* **Fast division by 32768**: `add.l d0,d0` / `swap d0`, instead of a 15-bit shift.
* **Register `a6` = `$dff000`** everywhere, so each access to a chip register uses
  a short 16-bit offset.
* **`movem`** loads several coordinates at once and extends them to 32 bits.
* **Blitter nasty** (`DMACON` bit 10) is switched on in the vector parts: when the
  CPU would only wait, the blitter may as well take all the cycles.
* **`BLTSIZE` last**: all registers of the next blit are prepared, then the CPU
  calculates the next one while the blitter works.
* **Low words only**: where a buffer does not cross a 64 KB boundary, only the
  low half of the pointers is changed.
* **Double buffers with `eor`**: one `eori.w` on the low word of an address in
  the copper list switches between two screens.

## Curiosities and bugs

* The clean exit at the end of `Start` is never reached, and it would crash: the
  saved stack pointer is never saved.
* `Arpeggio` adds the period to a table index in
  a way that cannot work. The song does not use this effect.
* In `FillPolygons`, a blitter wait jumps back to the start of *another* wait.
  Harmless.
* While S.L.L is displayed, the speed of the object R.W.O is set: a slip of copy
  and paste.
* The first vector part does not set the blitter masks (`BLTAFWM/BLTALWM`) and
  depends on the system having left `$ffff` in them. With the use of the system's
  copper list, this ties the demo to the state Kickstart leaves behind. In the
  WinUAE setup that was tested the masks hold something else: the original
  release fails there with a black screen and garbage after the title picture.
  `loader.s` sets them.
* `btst #14,DMACONR` (a byte access, so really bit 6) and `btst #6,DMACONR` occur
  in different parts. `WAITBLIT14` exists to rebuild both.
* Vention's code can be recognised by its markers: the lists end with `$456e`
  and `$4270`, which are the letters `En` and `Bp`.
* The scroller font picture is 256 lines high, of which less than a third is
  used. Below the letters, never displayed: *"Done by R.W.O/KEFRENS"*.
* The development time according to the end text: *"approximately 448 years!!"*

## The Python tools

All in `tools/`, standard library only. Each prints its usage when started
without arguments.

| Tool | Purpose |
|---|---|
| `build.py` | does everything: unpack, assemble, compare, previews |
| `decrunch.py` | ByteKiller decruncher for executables |
| `disasm.py` | generates `src/`, `copper/`, `data/` and includes from the unpacked binary and the map |
| `egregious.map` | the knowledge about the binary: names, types, comments |
| `m68k.py` | 68000 instruction decoder |
| `asm68k.py` | two-pass 68000 assembler for a subset of Devpac syntax, writes raw binaries and hunk files |
| `cpu68k.py` | 68000 emulator: translates basic blocks to Python functions, detects self-modifying code |
| `amiga.py` | A500 without ROM: copper, blitter, bitplanes, sprites, VBL; screenshots, picture checksums, memory dumps, code trace |
| `planar2png.py` | bitplanes to PNG |
| `lax2mod.py` | packed module to ProTracker |

`build.py --regenerate` writes the sources again from the original executable and
`egregious.map`. It overwrites manual changes; normally you do not need it.

`amiga.py` is made for this demo, not a general emulator: no sound, disk or ROM,
approximate DMA timing. Known difference: during the RGB plasma it shows stripes
outside the sprite curtains, at the far left and right, which a real display
probably does not show.
