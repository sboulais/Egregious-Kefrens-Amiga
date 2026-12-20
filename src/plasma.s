*----------------------------------------------------------------------
* src/plasma.s - one pixel plasma
* "4 BPLS ONE-PIXEL PLAZZMA".  The picture in memory has 128 lines; line n
* contains a pattern with a brightness/phase n.  Four bitplane pointers are
* set by the copper in EVERY raster line, so each line shows any row, and 15
* colours are reloaded in every line as well.
*----------------------------------------------------------------------

InitPlasmaTables:
* row numbers (0-127) -> colour offsets and bitplane offsets
	lea	PlasmaRows,a0
	lea	PlasmaRowOfs,a1
	move.w	#255,d1
.loop
	move.w	(a0),d0
	move.w	d0,d2
	add.w	d2,d2
	move.w	d2,(a0)+
	lsr.w	#1,d0
	addq.w	#1,d0
	mulu.w	#160,d0				; 160 bytes per row
	move.w	d0,(a1)+
	dbf	d1,.loop
	rts

ShowPlasma:
	WAITBLIT
	move.l	#CopBlank,d0
	bsr.w	SetPartCopper
	bsr.w	WaitVblank
	bsr.w	InitPlasmaTables
	lea	ColourShades,a0
	move.w	#1619,d0
.loop
	clr.l	(a0)+
	dbf	d0,.loop
	lea	ChipScreen,a0
	moveq	#39,d0
.loop2
	clr.l	(a0)+
	dbf	d0,.loop2
	lea	PlasmaPattern,a1		; pattern -> chip screen
	move.w	#5119,d0
.loop3
	move.l	(a1)+,(a0)+
	dbf	d0,.loop3
	bsr.w	BuildPlasmaCopper
	bsr.w	WaitVblank
	move.l	#CopPlasma,d0
	bsr.w	SetPartCopper
	move.w	#500,Timer
.loop4
	bsr.w	WaitVblank
	bsr.w	DrawPlasma
	cmpi.w	#131,SmcPlasmaLines+2		; first opens line by line
	beq.s	.skip
	addq.w	#1,SmcPlasmaLines+2
.skip
	subq.w	#1,Timer
	bne.s	.loop4
; close it when the phase is right
	move.w	#2,Timer
.loop5
	bsr.w	WaitVblank
	bsr.w	DrawPlasma
	clr.w	SmcPlasmaShade+2		; freeze the colours
	move.w	PlasmaZoomPhase(pc),d0
	lsr.w	#3,d0
	cmpi.w	#128,d0
	blt.s	.skip3
	bgt.s	.skip2
	subq.w	#1,Timer
.skip2
	move.w	#1200,SmcPlasmaShade+2
.skip3
	cmpi.w	#12,PlasmaZoomSpeed
	beq.s	.skip4
	addq.w	#1,PlasmaZoomSpeed
.skip4
	tst.w	Timer
	bne.s	.loop5
	rts

BuildPlasmaCopper:
	lea	PlasmaCopA,a0
; 132 lines of 20 copper instructions
	move.l	#BPL4PTL<<16,d4
	move.l	#BPL3PTL<<16,d3
	move.l	#BPL2PTL<<16,d2
	move.l	#BPL1PTL<<16,d1
	move.l	#$7d01fffe,d0			; wait line 125
	move.w	#131,d5
.loop
	move.l	d1,(a0)+
	move.l	d2,(a0)+
	move.l	d3,(a0)+
	move.l	d4,(a0)+
	move.l	#COLOR15<<16,(a0)+
	move.l	#COLOR14<<16,(a0)+
	move.l	#COLOR13<<16,(a0)+
	move.l	#COLOR12<<16,(a0)+
	move.l	#COLOR11<<16,(a0)+
	move.l	#COLOR10<<16,(a0)+
	move.l	#COLOR09<<16,(a0)+
	move.l	#COLOR08<<16,(a0)+
	move.l	#COLOR07<<16,(a0)+
	move.l	#COLOR06<<16,(a0)+
	move.l	#COLOR05<<16,(a0)+
	move.l	#COLOR04<<16,(a0)+
	move.l	#COLOR03<<16,(a0)+
	move.l	#COLOR02<<16,(a0)+
	move.l	#COLOR01<<16,(a0)+
	move.l	d0,(a0)+
	addi.l	#$1000000,d0
	dbf	d5,.loop
	move.l	#$ffdffffe,-4(a0)		; wait line 255, replaces the last WAIT
	move.w	#COP2LCH,(a0)+
	move.w	#(CopLower-Image+ORIGIN)>>16,(a0)+
	move.w	#COP2LCL,(a0)+
	move.w	#(CopLower-Image+ORIGIN)&$ffff,(a0)+
	move.l	#COPJMP2<<16,(a0)+
	move.l	#-2,(a0)
; copy for double buffering
	lea	PlasmaCopA,a0
	lea	PlasmaCopB,a1
	moveq	#-2,d1
.loop2
	move.l	(a0)+,d0
	move.l	d0,(a1)+
	cmp.l	d1,d0
	bne.s	.loop2
; rainbow of 180 colours, 4 bit per component
	lea	ColourTable,a0
	lea	$b4(a0),a1
	move.w	#$f00,d0
.loop3
	move.w	d0,(a0)+
	move.w	d0,(a1)+
	addi.w	#16,d0
	cmpi.w	#4080,d0
	bne.s	.loop3
.loop4
	move.w	d0,(a0)+
	move.w	d0,(a1)+
	subi.w	#$100,d0
	cmpi.w	#240,d0
	bne.s	.loop4
.loop5
	move.w	d0,(a0)+
	move.w	d0,(a1)+
	addq.w	#1,d0
	cmpi.w	#255,d0
	bne.s	.loop5
.loop6
	move.w	d0,(a0)+
	move.w	d0,(a1)+
	subi.w	#16,d0
	cmpi.w	#15,d0
	bne.s	.loop6
.loop7
	move.w	d0,(a0)+
	move.w	d0,(a1)+
	addi.w	#$100,d0
	cmpi.w	#3855,d0
	bne.s	.loop7
.loop8
	move.w	d0,(a0)+
	move.w	d0,(a1)+
	subq.w	#1,d0
	cmpi.w	#$f00,d0
	bne.s	.loop8
; 15 darker shades of it
	lea	ColourTable,a0
	move.w	#179,d4

.colour:
	move.w	(a0)+,d0
	lea	$166(a0),a1
	moveq	#14,d3

.shade:
* red - 1
	move.w	d0,d1
	andi.w	#$f00,d1
	subi.w	#$100,d1
	bpl.s	.skip
	moveq	#0,d1
; green - 1
.skip
	move.w	d0,d2
	andi.w	#$f0,d2
	subi.w	#16,d2
	bpl.s	.skip2
	moveq	#0,d2
.skip2
	or.w	d2,d1
; blue - 1
	move.w	d0,d2
	andi.w	#$f,d2
	subq.w	#1,d2
	bpl.s	.skip3
	moveq	#0,d2
.skip3
	or.w	d2,d1
	move.w	d1,(a1)
	move.w	d1,d0
	add.w	#360,a1
	dbf	d3,.shade
	dbf	d4,.colour
	rts

DrawPlasma:
	movem.l	PlasmaCopPtrs(pc),d0-d1
	exg	d0,d1
	movem.l	d0-d1,PlasmaCopPtrs
	move.w	d1,PlasmaCopL
	swap	d1
	move.w	d1,PlasmaCopH
	bsr.w	SetPlasmaRows
	bsr.w	SetPlasmaColours
	rts

SetPlasmaRows:
* reset the pointers of all the lines to the empty first row
	move.l	PlasmaCopPtrs(pc),a1
	addq.w	#2,a1
	btst.b	#6,DMACONR(a6)
	bne.s	SetPlasmaRows
	move.l	#PlasmaEmptyRow,BLTAPTH(a6)
	move.l	a1,BLTDPTH(a6)
	move.w	#$fff2,BLTAMOD(a6)
	move.w	#$42,BLTDMOD(a6)
	move.l	#$9f00000,BLTCON0(a6)		; channels AD, D=A
	move.w	#$2107,BLTSIZE(a6)		; 132 lines x 7 words
	lea	SineTable,a0			; amplitude of the vertical stretch
	add.w	PlasmaZoomPhase,a0
	move.w	(a0),SmcPlasmaZoom+2
	lea	PlasmaRowOfs,a0
	movem.w	PlasmaPhase1(pc),d0-d1

SmcPlasmaLines:
	move.w	#0,d3				; patched: number of lines - 1
	moveq	#40,d4
	move.w	#510,d6
	WAITBLIT

NextPlasmaLine:
	move.w	0(a0,d0.w),d2			; row = sum of two sines
	add.w	0(a0,d1.w),d2
	move.w	d3,d5				; vertical stretch around line 66
	subi.w	#66,d5

SmcPlasmaZoom:
	muls.w	#0,d5				; patched: sine
	add.l	d5,d5
	swap	d5
	addi.w	#66,d5
	cmpi.w	#131,d5
	bhi.s	.next
	mulu.w	#80,d5				; write four bitplane pointers
	move.w	d2,0(a1,d5.w)
	add.w	d4,d2
	move.w	d2,4(a1,d5.w)
	add.w	d4,d2
	move.w	d2,8(a1,d5.w)
	add.w	d4,d2
	move.w	d2,$c(a1,d5.w)

.next:
	subq.w	#2,d0
	and.w	d6,d0
	addq.w	#6,d1
	and.w	d6,d1
	dbf	d3,NextPlasmaLine
	addq.w	#4,PlasmaPhase1
	and.w	d6,PlasmaPhase1
	subq.w	#2,PlasmaPhase2
	and.w	d6,PlasmaPhase2
	move.w	PlasmaZoomSpeed(pc),d0
	add.w	d0,PlasmaZoomPhase
	andi.w	#$7fe,PlasmaZoomPhase
	rts
PlasmaCopPtrs:
	dc.l	PlasmaCopA
	dc.l	PlasmaCopB
PlasmaEmptyRow:
	dc.w	$000,$00e6
	dc.w	$000,$00ea
	dc.w	$000,$00ee
	dc.w	$0000
PlasmaPhase1:
	dc.w	$0000
PlasmaPhase2:
	dc.w	$0014
PlasmaPhase3:
	dc.w	$003c
PlasmaZoomPhase:
	dc.w	$0200
PlasmaZoomSpeed:
	dc.w	$0000

*----------------------------------------------------------------------
* Copy a vertical strip of the rainbow to each of the 15 colour columns of the
* copper list with the blitter, starting at a different hue for every column.
*----------------------------------------------------------------------
SetPlasmaColours:
	move.l	PlasmaCopPtrs(pc),a1
	add.w	#18,a1
	move.w	#8449,d5			; 132 lines x 1 word
	lea	ColourTable,a0
	lea	PlasmaRows,a2
	move.w	PlasmaPhase3(pc),d1
	moveq	#14,d0

SmcPlasmaShade:
	move.w	#0,d4				; patched: darker version
	move.w	#360,d6
	move.w	#510,d7
	WAITBLIT
	move.l	#$4e,BLTAMOD(a6)
	move.l	#$9f00000,BLTCON0(a6)		; channels AD, D=A

.column:
	WAITBLIT
	move.w	0(a2,d1.w),d2			; hue offset
	lea	0(a0,d2.w),a3
	add.w	d4,a3
	move.l	a3,BLTAPTH(a6)
	move.l	a1,BLTDPTH(a6)
	move.w	d5,BLTSIZE(a6)
	add.w	d6,d4				; next shade
	addq.w	#4,a1
	addq.w	#8,d1
	and.w	d7,d1
	dbf	d0,.column
	addq.w	#4,PlasmaPhase3
	and.w	d7,PlasmaPhase3
	rts

	include	"copper/plasma.s"

	include	"copper/wavepicture.s"
