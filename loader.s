*======================================================================
* Loader for EGREGIOUS: turns the absolute binary into a program for the CLI.
*
* It replaces the cruncher stub of the original file (ByteKiller), which had
* the same job: put the demo at $10804 and jump to it.
*
* Assemble egregious.s to "egregious.bin" first, then this file to disk as an
* executable.  Whether the assembler stored egregious.bin as a raw binary or
* with an AmigaDOS hunk header does not matter: a header is skipped.
*
* The demo overwrites everything from $10800 to $7ffff and does not return:
* reset the machine afterwards.  The program is about 300 KB in one piece, so a
* machine with 1 MB is recommended, as for the original.
*======================================================================

	opt	o-

DEST	equ	$10804			; ORIGIN of egregious.s
ENTRY	equ	DEST+$23c5a		; label Start of egregious.s
COPIER	equ	$400			; free place for the copy routine

	section	loader,code

Loader:
	move.l	4.w,a6
	jsr	-132(a6)		; Forbid()
	lea	$dff000,a5
	move.w	#$7fff,$9a(a5)		; no interrupts: memory is overwritten
	tst.w	$02(a5)			; dummy read, for old Agnus
.blit
	btst	#6,$02(a5)		; DMACONR bit 14 (byte access), BBUSY
	bne.s	.blit
	move.w	#$01a0,$96(a5)		; no bitplane, copper and sprite DMA either
	move.l	#$ffffffff,$44(a5)	; BLTAFWM, BLTALWM

	lea	Demo(pc),a0
	cmp.l	#$3f3,(a0)		; hunk file?
	bne.s	.raw
	lea	32(a0),a0		; header of a file with one hunk
.raw
	lea	DEST,a1
	move.l	#DemoEnd-Demo,d0

* The copy may overlap this very program: run it from a safe place.
	lea	Copy(pc),a2
	lea	COPIER.w,a3
	moveq	#(CopyEnd-Copy)/2-1,d1
.move
	move.w	(a2)+,(a3)+
	dbf	d1,.move
	lea	COPIER.w,a3
	jmp	(a3)

* Overlapping copy of d0 bytes from a0 to a1, position independent.
Copy:
	cmp.l	a1,a0
	bhs.s	.up
	add.l	d0,a0			; destination above source: backwards
	add.l	d0,a1
.down
	move.w	-(a0),-(a1)
	subq.l	#2,d0
	bne.s	.down
	bra.s	.go
.up
	move.w	(a0)+,(a1)+
	subq.l	#2,d0
	bne.s	.up
.go
	jmp	ENTRY			; the demo enables the interrupts it needs
CopyEnd:

	even
Demo:
	incbin	"egregious.bin"
	even
DemoEnd:

	end
