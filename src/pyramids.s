*----------------------------------------------------------------------
* src/pyramids.s - ten transparent pyramid bobs (by Vention)
* "Add.Coding (pyramid-bobs)... Vention": this part was written by another
* coder and it shows (jmp label(pc), tables with ASCII markers 'En' 'Bp' 'Nu').
* One pyramid is drawn per frame into an 80x65 buffer and then blitted ten
* times as a bob, so ten filled transparent vector objects cost as much as one.
*----------------------------------------------------------------------

ShowPyramids:
	move.w	#$8400,DMACON(a6)		; enable BLITTER-NASTY
	move.l	#PyrColours,FadeCopper
	move.l	#PyrPalette,FadeTarget
	move.w	#15,FadeCount
	move.l	#CopPyramids,d0
	bsr.w	SetPartCopper
	lea	ChipScreen,a0
	lea	PyrClearEnd,a1
.loop
	clr.l	(a0)+
	cmp.l	a0,a1
	bge.s	.loop
; clear the bob area, fill the lists with 'En' markers
	lea	PyrSpare,a0
	lea	PyrFillList,a1
.loop2
	clr.l	(a0)+
	cmp.l	a1,a0
	bcs.s	.loop2
	lea	ChipScreen,a0
	move.l	#$456e456e,d0
.loop3
	move.l	d0,(a1)+
	cmp.l	a0,a1
	bcs.s	.loop3
; phase 1: ten bobs fixed to the points of a rotating object
.loop4
	bsr.w	WaitVblank
	bsr.w	FadeStep
	bsr.w	SwapPyrBuffers
	bsr.w	FillPolygons
	bsr.w	RotatePyramid
	bsr.w	RotateObject
	bsr.w	ClipPolygons
	addi.w	#12,PyrAngleY			; rotation of the pyramid
	addi.w	#0,PyrAngleZ
	addi.w	#12,PyrAngleX
	addi.w	#18,ObjAngleY			; rotation of the object
	addi.w	#12,ObjAngleZ
	addi.w	#10,ObjAngleX
	bsr.w	ClearPyrScreen
	bsr.w	DrawBobs
	addq.w	#1,PyrFrame
	cmpi.w	#200,PyrFrame
	ble.s	.loop4
	move.l	#BlackPalette,FadeTarget
	cmpi.w	#216,PyrFrame
	ble.w	.loop4
; phase 2: the bobs fly on independent sine paths
	move.l	#PyrPalette,FadeTarget

.paths:
	bsr.w	WaitVblank
	bsr.w	FadeStep
	bsr.w	SwapPyrBuffers
	bsr.w	FillPolygons
	bsr.w	RotatePyramid
	bsr.w	ClipPolygons
	addi.w	#12,PyrAngleY
	addi.w	#0,PyrAngleZ
	addi.w	#12,PyrAngleX
	bsr.w	MoveBobs
	bsr.w	ClearPyrScreen
	bsr.w	DrawBobs
	addq.w	#1,PyrFrame
	cmpi.w	#450,PyrFrame
	ble.s	.paths
	move.l	#BlackPalette,FadeTarget
	cmpi.w	#466,PyrFrame
	ble.w	.paths
	move.w	#$400,DMACON(a6)		; disable BLITTER-NASTY
	rts

*----------------------------------------------------------------------
* New positions from BobPath; each bob has its own speed.
*----------------------------------------------------------------------
MoveBobs:
	lea	BobPath,a0
	lea	BobPhases(pc),a2
	lea	BobSpeeds(pc),a3
	lea	BobX(pc),a4
	move.w	BobSpeedOfs,d0
	move.w	BobSpeedOfs,d6
	moveq	#9,d7
	move.w	#1440,d3
.loop
	move.w	(a2),d1
	move.w	$14(a2),d2
	move.w	0(a0,d1.w),d4
	move.w	0(a0,d2.w),d5
	move.w	d4,2(a4)			; x
	lsr.w	#2,d5
	move.w	d5,$16(a4)			; y
	move.w	0(a3,d0.w),d1
	add.w	d1,(a2)
	move.w	$14(a3,d0.w),d2
	add.w	d2,$14(a2)
	cmp.w	$14(a2),d3			; wrap around
	bgt.s	.skip
	sub.w	d3,$14(a2)
.skip
	cmp.w	(a2)+,d3
	bgt.s	.skip2
	sub.w	d3,-2(a2)
.skip2
	addq.w	#2,d0
	addq.w	#4,a4
	dbf	d7,.loop
	rts

ClearPyrScreen:
	WAITBLIT
	move.l	PyrScreenPtr,BLTDPTH(a6)
	clr.w	BLTDMOD(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.w	#$aa14,BLTSIZE(a6)		; 680 lines x 20 words
	rts

*----------------------------------------------------------------------
* Make the mask and draw the ten bobs with cookie cut blits, the two halves of
* the bitplanes alternating: five magenta and five white pyramids that mix.
*----------------------------------------------------------------------
DrawBobs:
	lea	PyrFillPtr,a0
	lea	BobX,a1
	lea	BobY,a2
	lea	PyrScreenPtr,a3
	moveq	#0,d5
	move.l	(a0),d3
; mask = plane 0 OR plane 1
	WAITBLIT
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	d3,BLTAPTH(a6)
	addi.l	#650,d3
	move.l	d3,BLTBPTH(a6)
	move.l	#PyrMask,BLTDPTH(a6)
	move.l	#$dfc0000,BLTCON0(a6)		; channels ABD, D=A OR B
	move.l	#$20002,BLTBMOD(a6)
	move.w	#2,BLTDMOD(a6)
	move.w	#$1004,BLTSIZE(a6)		; 64 lines x 4 words
	moveq	#9,d2

NextBob:
	move.l	(a0),d3
	move.l	(a1)+,d0
	move.l	(a2)+,d1
	cmpi.w	#216,PyrFrame
	bge.s	.skip
	subi.l	#32,d0
	subi.l	#32,d1
.skip
	move.l	(a3),d4
	eori.l	#$3520,d5
	add.l	d5,d4
	mulu.w	#40,d1
	add.l	d4,d1
	ror.l	#4,d0				; x & 15 = blitter shift
	add.w	d0,d0
	add.w	d0,d1
	swap	d0
	move.w	d0,SmcBobBltcon+4
	addi.w	#4042,d0			; merge with BLTCON0
	move.w	d0,SmcBobBltcon+2
	moveq	#1,d7

NextBobPlanes:
	WAITBLIT
	move.l	#PyrMask,BLTAPTH(a6)
	move.l	d3,BLTBPTH(a6)
	move.l	d1,BLTCPTH(a6)
	move.l	d1,BLTDPTH(a6)
	move.l	#$1e0000,BLTCMOD(a6)
	move.l	#$1e,BLTAMOD(a6)

SmcBobBltcon:
	move.l	#$fca0000,BLTCON0(a6)		; patched: D = AB OR (NOT A)C, shift x
	move.w	#$1005,BLTSIZE(a6)		; 64 lines x 5 words
	addi.l	#650,d3
	addi.l	#6800,d1
	dbf	d7,NextBobPlanes
	dbf	d2,NextBob
	rts
PyrFillPtr:					; double buffer of the bob image
	dc.l	PyrBobsEnd
PyrFillPtr2:
	dc.l	PyrBobsEnd+1300
PyrScreenPtr:					; double buffer of the screen
	dc.l	ChipScreen
PyrScreenPtr2:
	dc.l	ChipScreen+27200
PyrBoxPtr:					; bounding boxes of both bob images
	dc.l	PyrBoxes
PyrBoxPtr2:
	dc.l	PyrBoxes2

SwapPyrBuffers:
	move.l	PyrBoxPtr,d0
	move.l	PyrBoxPtr2,PyrBoxPtr
	move.l	d0,PyrBoxPtr2
	move.l	PyrFillPtr,d0
	move.l	PyrFillPtr2,PyrFillPtr
	move.l	d0,PyrFillPtr2
	move.l	PyrScreenPtr,d0
	move.l	PyrScreenPtr2,PyrScreenPtr
	move.l	d0,PyrScreenPtr2
	lea	PyrBpl1,a0
	lea	PyrBpl2,a1
	lea	PyrBpl3,a2
	lea	PyrBpl4,a3
	addi.w	#480,d0
	move.w	d0,6(a0)
	addi.w	#6800,d0
	move.w	d0,6(a1)
	addi.w	#6800,d0
	move.w	d0,6(a2)
	addi.w	#6800,d0
	move.w	d0,6(a3)
	rts
PyrFillDest:
	dc.l	PyrBobs
PyrFillDest2:
	dc.l	PyrBobsEnd

*----------------------------------------------------------------------
* Hidden face removal and clipping.  Fills PyrLines, PyrExtents and PyrFillList
*----------------------------------------------------------------------
ClipPolygons:
	lea	PyrFillList,a0
	move.l	PyrBoxPtr,a1
	move.l	PyrFacesPtr,a2
	lea	PyrExtents,a3
	lea	PyrLines,a4

.plane:
	move.l	#$1000,(a3)
	move.l	#$1000,4(a3)
	move.w	#-1,d7

.face:
	lea	PyrPoints,a5
	move.l	-4(a2),d6			; three points of the face
	lsl.l	#3,d6
	move.w	0(a5,d6.w),d3
	move.w	2(a5,d6.w),d4
	swap	d6
	move.w	0(a5,d6.w),d1
	move.w	2(a5,d6.w),d0
	sub.w	d3,d1
	sub.w	d4,d0
	move.w	(a2),d6
	lsl.w	#3,d6
	sub.w	0(a5,d6.w),d3
; visible?
	sub.w	2(a5,d6.w),d4
	muls.w	d1,d4
	muls.w	d3,d0
	cmp.l	d4,d0
	bge.s	.edge
.loop
	tst.w	(a2)+
	bpl.s	.loop
	jmp	.nextface(pc)

.edge:
	move.l	-4(a2),d5
	lsl.l	#3,d5
	move.w	0(a5,d5.w),d0
	move.w	2(a5,d5.w),d1
	swap	d5
	move.w	0(a5,d5.w),d2
	move.w	2(a5,d5.w),d3
; sort by y, then by x
	cmp.w	d1,d3
	bne.s	.skip
	cmp.w	d0,d2
.skip
	bgt.w	.skip2
	exg	d3,d1
	exg	d2,d0
; clip against x = 64
.skip2
	move.w	#64,d5
	cmp.w	d5,d0
	blt.s	.skip3
	cmp.w	d5,d2
	bge.w	.skip28
.skip3
	cmp.w	d5,d0
	bge.s	.skip4
	cmp.w	d5,d2
	blt.s	.skip12
.skip4
	move.w	d0,d6
	move.w	d1,d4
	sub.w	d3,d4
	ext.l	d4
	lsl.l	#8,d4
	sub.w	d2,d6
	beq.s	.skip5
	divs.w	d6,d4
	move.w	d5,d6
	sub.w	d2,d6
	muls.w	d6,d4
	lsr.l	#8,d4
.skip5
	add.w	d3,d4
	move.w	d5,(a3)
	cmp.w	d0,d2
	bgt.s	.skip6
	move.w	d5,d0
	move.w	d4,d1
	bra.w	.skip7
.skip6
	move.w	d5,d2
	move.w	d4,d3
; two lines on the clipping border close the polygon
.skip7
	cmpi.w	#0,d4
	bgt.s	.skip8
	move.w	#0,d4
.skip8
	cmpi.w	#64,d4
	blt.s	.skip9
	move.w	#64,d4
.skip9
	tst.w	d7
	bmi.s	.skip11
	cmp.w	d4,d7
	bgt.s	.skip10
	exg	d4,d7
.skip10
	move.w	d5,(a4)+
	move.w	d4,(a4)+
	move.w	d5,(a4)+
	move.w	d7,(a4)+
	move.w	#-1,d7
	bra.w	.skip12
.skip11
	move.w	d4,d7
; clip against x = 0
.skip12
	move.w	#0,d5
	cmp.w	d5,d0
	bgt.s	.skip13
	cmp.w	d5,d2
	blt.w	.skip28
.skip13
	cmp.w	d5,d0
	blt.s	.skip14
	cmp.w	d5,d2
	bgt.s	.skip17
.skip14
	move.w	d0,d6
	move.w	d1,d4
	sub.w	d3,d4
	ext.l	d4
	lsl.l	#8,d4
	sub.w	d2,d6
	beq.s	.skip15
	divs.w	d6,d4
	move.w	d5,d6
	sub.w	d2,d6
	muls.w	d4,d6
	lsr.l	#8,d6
.skip15
	add.w	d3,d6
	move.w	d5,2(a3)
	cmp.w	d0,d2
	blt.s	.skip16
	move.w	d5,d0
	move.w	d6,d1
	bra.w	.skip17
.skip16
	move.w	d5,d2
	move.w	d6,d3
; clip against y = 0 and y = 64
.skip17
	move.w	#0,d5
	cmp.w	d5,d3
	blt.w	.skip28
	cmp.w	d5,d1
	bgt.s	.skip19
	move.w	d0,d4
	move.w	d1,d6
	sub.w	d2,d4
	ext.l	d4
	lsl.l	#8,d4
	sub.w	d3,d6
	beq.s	.skip18
	divs.w	d6,d4
	move.w	d5,d6
	sub.w	d1,d6
	muls.w	d4,d6
	lsr.l	#8,d6
.skip18
	add.w	d0,d6
	move.w	d5,d1
	move.w	d6,d0
.skip19
	move.w	#64,d5
	cmp.w	d5,d1
	bgt.s	.skip28
	cmp.w	d5,d3
	blt.s	.skip21
	move.w	d0,d4
	move.w	d1,d6
	sub.w	d2,d4
	ext.l	d4
	lsl.l	#8,d4
	sub.w	d3,d6
	beq.s	.skip20
	divs.w	d6,d4
	move.w	d5,d6
	sub.w	d1,d6
	muls.w	d4,d6
	lsr.l	#8,d6
.skip20
	add.w	d0,d6
	move.w	d5,d3
	move.w	d6,d2
; extents
.skip21
	cmp.w	(a3),d0
	bmi.s	.skip22
	move.w	d0,(a3)
.skip22
	cmp.w	2(a3),d2
	bpl.s	.skip23
	move.w	d2,2(a3)
.skip23
	cmp.w	(a3),d2
	bmi.s	.skip24
	move.w	d2,(a3)
.skip24
	cmp.w	2(a3),d0
	bpl.s	.skip25
	move.w	d0,2(a3)
.skip25
	cmp.w	4(a3),d3
	bmi.s	.skip26
	move.w	d3,4(a3)
.skip26
	cmp.w	6(a3),d1
	bpl.s	.skip27
	move.w	d1,6(a3)
.skip27
	move.w	d0,(a4)+			; store the clipped line
	move.w	d1,(a4)+
	move.w	d2,(a4)+
	move.w	d3,(a4)+
.skip28
	tst.w	(a2)+
	bpl.w	.edge

.nextface:
	addq.w	#8,a2
	cmpi.w	#$456e,-4(a2)			; 'En' marker
	bne.w	.face
	cmpi.w	#$1000,6(a3)
	bne.s	.skip29
	move.l	(a1),(a3)
	move.l	4(a1),4(a3)
	bra.w	.skip34
; the area to fill is the union of this frame's and the last frame's box
.skip29
	movem.l	(a3),d1-d2
	move.l	(a1),d0
	cmp.w	2(a3),d0
	bpl.s	.skip30
	move.w	d0,2(a3)
.skip30
	swap	d0
	cmp.w	(a3),d0
	bmi.s	.skip31
	move.w	d0,(a3)
.skip31
	move.l	4(a1),d0
	cmp.w	6(a3),d0
	bpl.s	.skip32
	move.w	d0,6(a3)
.skip32
	swap	d0
	cmp.w	4(a3),d0
	bmi.s	.skip33
	move.w	d0,4(a3)
.skip33
	move.l	d1,(a1)
	move.l	d2,4(a1)
; precompute BLTxPT, modulo and BLTSIZE of the fill blit
.skip34
	moveq	#0,d0
	move.w	(a3),d2
	move.w	d2,d6
	sub.w	2(a3),d2
	moveq	#5,d3
	lsr.w	#4,d2
	addq.w	#2,d2
	sub.w	d2,d3
	lsl.w	#1,d3
	lsr.w	#3,d6
	move.w	4(a3),d1
	move.w	d1,d0
	sub.w	6(a3),d1
	beq.s	.skip35
	mulu.w	#10,d0
	lsl.w	#6,d1
	add.w	d6,d0
	add.b	d2,d1
	move.l	d0,d2
	add.l	PyrFillDest,d0
	add.l	PyrFillDest2,d2
	move.l	d0,(a0)+
	move.l	d2,(a0)+
	move.w	d3,(a0)+
	move.w	d1,(a0)+
.skip35
	tst.w	-2(a2)				; last plane?
	bmi.s	.sortlines
	addi.l	#650,PyrFillDest
	addi.l	#650,PyrFillDest2
	addq.w	#2,a2
	addq.w	#8,a3
	addq.w	#8,a1
	move.w	#$4270,(a4)+
	jmp	.plane(pc)

.sortlines:
	move.w	#$456e,(a0)
	move.l	#$4270ffff,(a4)			; 'Bp' + end
	lea	PyrLines-8,a0
; An edge shared by two visible faces would be drawn twice and cancel itself:
; mark both copies with 'Nu' so that neither is drawn.
.loop2
	addq.w	#8,a0
.loop3
	move.l	a0,a1
	move.l	(a0),d0
	move.l	4(a0),d1
.loop4
	cmpi.w	#$4270,(a1)
	beq.s	.skip36
	addq.w	#8,a1
	cmp.l	(a1),d0
	bne.s	.loop4
	cmp.l	4(a1),d1
	bne.s	.loop4
	move.w	#$4e75,(a0)
	move.w	#$4e75,(a1)
	jmp	.loop4(pc)
.skip36
	cmpi.w	#$4270,(a0)
	bne.s	.loop2
	addq.w	#2,a0
	tst.w	(a0)
	bpl.s	.loop3
; erase the lines of the last frame by drawing them again (XOR)
	lea	PyrLineList,a0
.loop5
	cmpi.w	#$456e,(a0)
	beq.s	.makelines
	move.l	(a0)+,a1
	move.w	(a0)+,d0
	move.w	(a0)+,d1
	WAITBLIT
	clr.w	BLTCDAT(a6)
	move.l	#$ffff8000,BLTBDAT(a6)
	move.w	#$a,BLTDMOD(a6)
	move.w	#$a,BLTCMOD(a6)
	eor.w	d0,0(a1,d1.w)
	move.l	(a0)+,BLTCON0(a6)
	move.l	(a0),BLTCPTH(a6)
	move.l	(a0)+,BLTDPTH(a6)
	move.w	(a0)+,BLTAPTL(a6)
	move.l	(a0)+,BLTBMOD(a6)
	move.w	(a0)+,BLTSIZE(a6)
	jmp	.loop5(pc)

.makelines:
* convert the edges to register values and draw them
	move.l	#PyrBobs,PyrFillDest
	move.l	PyrFillPtr,PyrFillDest2
	lea	PyrLines,a4
	lea	PyrLineList,a0
	move.l	#PyrBobs,a5

.nextline:
	cmpi.w	#$4270,(a4)
	bne.s	.line
	add.l	#650,a5
	addq.w	#2,a4
	jmp	.nextline(pc)

.line:
	tst.w	(a4)
	bpl.s	.skip37
	move.w	#$456e,(a0)
	rts
.skip37
	move.w	(a4)+,d0
	move.w	(a4)+,d1
	move.w	(a4)+,d2
	move.w	(a4)+,d3
	cmpi.w	#$4e75,d0
	beq.s	.nextline
	sub.w	d0,d2
	sub.w	d1,d3
	mulu.w	#10,d1
	move.w	d0,d4
	lsr.w	#3,d4
	andi.w	#$fffe,d4
	add.w	d4,d1
	moveq	#15,d5
	and.l	d5,d0
	move.w	d0,d4
	ror.l	#4,d0
	not.w	d4
	and.w	d5,d4
	moveq	#0,d5
	bset.l	d4,d5
	move.w	#4,d0
	tst.w	d2
	bpl.s	.skip38
	addq.w	#1,d0
	neg.w	d2
.skip38
	cmp.w	d2,d3				; octant
	ble.s	.skip39
	exg	d2,d3
	subq.w	#4,d0
	add.w	d0,d0
.skip39
	move.w	d3,d4
	sub.w	d2,d4
	add.w	d4,d4
	add.w	d4,d4
	add.w	d3,d3
	move.w	d3,d6
	sub.w	d2,d6
	bpl.s	.skip40
	ori.w	#$10,d0
.skip40
	add.w	d3,d3
	add.w	d0,d0
	add.w	d0,d0
	addq.w	#1,d2
	lsl.w	#6,d2
	ori.w	#2,d2
	swap	d3
	move.w	d4,d3
	ori.l	#$b5a0003,d0
	move.w	d1,d4
	add.l	a5,d1
	move.l	a5,(a0)+
	move.w	d5,(a0)+
	move.w	d4,(a0)+
	move.l	d0,(a0)+
	move.l	d1,(a0)+
	move.w	d6,(a0)+
	move.l	d3,(a0)+
	move.w	d2,(a0)+
	WAITBLIT
	move.l	#$ffff8000,BLTBDAT(a6)
	clr.w	BLTCDAT(a6)
	move.w	#$a,BLTCMOD(a6)
	move.w	#$a,BLTDMOD(a6)
	eor.w	d5,0(a5,d4.w)
	move.l	d0,BLTCON0(a6)
	move.l	d1,BLTCPTH(a6)
	move.w	d6,BLTAPTL(a6)
	move.l	d1,BLTDPTH(a6)
	move.l	d3,BLTBMOD(a6)
	move.w	d2,BLTSIZE(a6)
	jmp	.nextline(pc)

FillPolygons:
* Fill all the planes of the bob, using the prepared values.
	lea	PyrFillList,a0
	cmpi.w	#$456e,(a0)
	beq.w	.skip
.loop
	WAITBLIT
	move.l	#$9f00012,BLTCON0(a6)		; channels AD, D=A
	move.l	(a0)+,BLTAPTH(a6)
	move.l	(a0)+,BLTDPTH(a6)
	move.w	(a0),BLTAMOD(a6)
	move.w	(a0)+,BLTDMOD(a6)
	move.w	(a0)+,BLTSIZE(a6)
	cmpi.w	#$456e,(a0)
	beq.w	.skip
	btst.b	#6,DMACONR(a6)			; wrong loop target in the original: harmless
	bne.s	.loop
	move.l	(a0)+,BLTAPTH(a6)
	move.l	(a0)+,BLTDPTH(a6)
	move.w	(a0),BLTAMOD(a6)
	move.w	(a0)+,BLTDMOD(a6)
	move.w	(a0)+,BLTSIZE(a6)
	cmpi.w	#$456e,(a0)
	beq.w	.skip
	WAITBLIT
	move.l	(a0)+,BLTAPTH(a6)
	move.l	(a0)+,BLTDPTH(a6)
	move.w	(a0),BLTAMOD(a6)
	move.w	(a0)+,BLTDMOD(a6)
	move.w	(a0)+,BLTSIZE(a6)
	cmpi.w	#$456e,(a0)
	beq.s	.skip
	WAITBLIT
	move.l	(a0)+,BLTAPTH(a6)
	move.l	(a0)+,BLTDPTH(a6)
	move.w	(a0),BLTAMOD(a6)
	move.w	(a0)+,BLTDMOD(a6)
	move.w	(a0)+,BLTSIZE(a6)
	cmpi.w	#$456e,(a0)
	beq.w	.skip
.skip
	rts

*----------------------------------------------------------------------
* Rotation with SELF MODIFYING CODE: the sine values are written into the
* immediate operands of twelve MULS instructions.
*----------------------------------------------------------------------
RotatePyramid:
	lea	PyrAngleY(pc),a3
	lea	PyrAngleZ(pc),a4
	lea	PyrAngleX(pc),a5
	move.w	#2046,d0
	and.w	d0,(a3)
	and.w	d0,(a4)
	and.w	d0,(a5)
	move.w	(a5),d0
	move.w	(a3),d1
	move.w	(a4),d2
	lea	SineTable,a0
	lea	$200(a0),a1
	lea	SmcPyrRotZ+2(pc),a3
	move.w	0(a1,d0.w),(a3)
	move.w	0(a0,d0.w),4(a3)
	move.w	0(a0,d0.w),8(a3)
	move.w	0(a1,d0.w),$c(a3)
	lea	SmcPyrRotX+2(pc),a3
	move.w	0(a1,d1.w),(a3)
	move.w	0(a0,d1.w),4(a3)
	move.w	0(a0,d1.w),8(a3)
	move.w	0(a1,d1.w),$c(a3)
	lea	SmcPyrRotY+2(pc),a3
	move.w	0(a0,d2.w),(a3)
	move.w	0(a1,d2.w),4(a3)
	move.w	0(a0,d2.w),8(a3)
	move.w	0(a1,d2.w),$c(a3)
	lea	PyrPoints,a1
	move.l	PyrCornersPtr,a0

NextPyrPoint:
	move.w	(a0),d0
	addq.l	#2,a0
	move.w	(a0),d1
	addq.l	#2,a0
	move.w	(a0),d2
	addq.l	#2,a0
	move.w	d0,d3
	move.w	d1,d4
	move.w	d2,d5

SmcPyrRotZ:
	muls.w	#100,d0
	muls.w	#100,d1
	muls.w	#100,d3
	muls.w	#100,d4
	sub.l	d1,d0
	swap	d0
	lsl.w	#1,d0
	add.l	d3,d4
	swap	d4
	lsl.w	#1,d4
	move.l	d4,d1
	move.l	d0,d3

SmcPyrRotX:
	muls.w	#100,d4
	muls.w	#100,d2
	muls.w	#100,d1
	muls.w	#100,d5
	sub.l	d2,d4
	swap	d4
	lsl.w	#1,d4
	add.l	d1,d5
	swap	d5
	lsl.w	#1,d5
	move.l	d5,d2

SmcPyrRotY:
	muls.w	#100,d0
	muls.w	#100,d2
	muls.w	#100,d5
	muls.w	#100,d3
	add.l	d2,d0
	swap	d0
	lsl.w	#1,d0
	sub.l	d3,d5
	swap	d5
	lsl.w	#1,d5
	ext.l	d0
	ext.l	d4
	lsl.l	#8,d0
	lsl.l	#8,d4
	lsl.l	#1,d0
	lsl.l	#1,d4
	sub.w	PyrDistance,d5
; perspective
	divs.w	d5,d0
	divs.w	d5,d4
	addi.w	#32,d0
	addi.w	#32,d4
	move.w	d0,(a1)+
	move.w	d4,(a1)+
	move.w	d5,(a1)+
	addq.l	#2,a1
	cmpi.w	#$456e,(a0)
	bne.w	NextPyrPoint
	rts

RotateObject:
	lea	ObjAngleY(pc),a3
	lea	ObjAngleZ(pc),a4
	lea	ObjAngleX(pc),a5
	move.w	#2046,d0
	and.w	d0,(a3)
	and.w	d0,(a4)
	and.w	d0,(a5)
	move.w	(a5),d0
	move.w	(a3),d1
	move.w	(a4),d2
	lea	SineTable,a0
	lea	$200(a0),a1
	lea	SmcObjRotZ+2(pc),a3
	move.w	0(a1,d0.w),(a3)
	move.w	0(a0,d0.w),4(a3)
	move.w	0(a0,d0.w),8(a3)
	move.w	0(a1,d0.w),$c(a3)
	lea	SmcObjRotX+2(pc),a3
	move.w	0(a1,d1.w),(a3)
	move.w	0(a0,d1.w),4(a3)
	move.w	0(a0,d1.w),8(a3)
	move.w	0(a1,d1.w),$c(a3)
	lea	SmcObjRotY+2(pc),a3
	move.w	0(a0,d2.w),(a3)
	move.w	0(a1,d2.w),4(a3)
	move.w	0(a0,d2.w),8(a3)
	move.w	0(a1,d2.w),$c(a3)
	lea	BobObject,a0
	lea	BobX,a1
	lea	BobY,a2

NextObjPoint:
	move.w	(a0)+,d0
	move.w	(a0)+,d1
	move.w	(a0)+,d2
	move.w	d0,d3
	move.w	d1,d4
	move.w	d2,d5

SmcObjRotZ:
	muls.w	#100,d0
	muls.w	#100,d1
	muls.w	#100,d3
	muls.w	#100,d4
	sub.l	d1,d0
	swap	d0
	lsl.w	#1,d0
	add.l	d3,d4
	swap	d4
	lsl.w	#1,d4
	move.l	d4,d1
	move.l	d0,d3

SmcObjRotX:
	muls.w	#100,d4
	muls.w	#100,d2
	muls.w	#100,d1
	muls.w	#100,d5
	sub.l	d2,d4
	swap	d4
	lsl.w	#1,d4
	add.l	d1,d5
	swap	d5
	lsl.w	#1,d5
	move.l	d5,d2

SmcObjRotY:
	muls.w	#100,d0
	muls.w	#100,d2
	muls.w	#100,d5
	muls.w	#100,d3
	add.l	d2,d0
	swap	d0
	lsl.w	#1,d0
	sub.l	d3,d5
	swap	d5
	lsl.w	#1,d5
	ext.l	d0
	ext.l	d4
	lsl.l	#8,d0
	lsl.l	#8,d4
	lsl.l	#1,d0
	lsl.l	#1,d4
	subi.w	#8000,d5
; perspective, result goes straight to BobX and BobY
	divs.w	d5,d0
	divs.w	d5,d4
	addi.w	#160,d0
	addi.w	#76,d4
	move.w	d0,2(a1)
	addq.l	#4,a1
	move.w	d4,2(a2)
	addq.l	#4,a2
	cmpi.w	#$456e,(a0)
	bne.w	NextObjPoint
	rts
