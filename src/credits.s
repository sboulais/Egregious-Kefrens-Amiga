*----------------------------------------------------------------------
* src/credits.s - the authors' names as filled vector objects
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Laxity, Vention, R.W.O and S.L.L: flat objects that rotate and fly away,
* drawn in a 352x290 one bitplane screen.  Blitter lines + one blitter fill.
*----------------------------------------------------------------------
ShowCredits:
	bsr.w	InitCredits
	move.w	#$8400,DMACON(a6)		; blitter has priority over the CPU
	move.l	#CopCredits,COP2LCH(a6)
; "LAXITY"
	move.w	#4,CreditNumber
	move.l	#RampBlue,CreditRamp
	move.w	#90,CreditZ
	move.w	#75,Timer
; no more than 25 frames per second
.loop
	tst.w	FrameCount
	bne.s	.skip
	bsr.w	WaitVblank
.skip
	bsr.w	WaitVblank
	clr.w	FrameCount
	bsr.w	DrawCredit
	move.w	Timer(pc),d0			; accelerate one of the rotations
	subi.w	#100,d0
	neg.w	d0
	lsr.w	#6,d0
	add.w	d0,d0
	add.w	d0,ObjLaxity+6
	subq.w	#1,Timer
	bne.s	.loop
	move.w	#18,ObjLaxity+8			; then spin on the two other axes..
	move.w	#20,ObjLaxity+10
	move.w	#150,Timer
.loop2
	bsr.w	WaitVblank
	bsr.w	DrawCredit
	move.w	Timer(pc),d0
	subi.w	#150,d0
	neg.w	d0
	lsr.w	#3,d0
	add.w	d0,CreditZ			; ..while flying away
	subq.w	#1,Timer
	bne.s	.loop2
; "VENTION"
	move.w	#0,CreditNumber
	move.w	#122,CreditZ
	move.l	#RampMagenta,CreditRamp
	move.w	#75,Timer
.loop3
	bsr.w	WaitVblank
	bsr.w	DrawCredit
	move.w	Timer(pc),d0
	subi.w	#100,d0
	neg.w	d0
	lsr.w	#6,d0
	add.w	d0,d0
	sub.w	d0,ObjVention+6
	subq.w	#1,Timer
	bne.s	.loop3
	move.w	#20,ObjVention+8
	move.w	#16,ObjVention+10
	move.w	#150,Timer
.loop4
	bsr.w	WaitVblank
	bsr.w	DrawCredit
	move.w	Timer(pc),d0
	subi.w	#150,d0
	neg.w	d0
	lsr.w	#3,d0
	add.w	d0,CreditZ
	subq.w	#1,Timer
	bne.s	.loop4
; "R.W.O"
	move.w	#8,CreditNumber
	move.w	#90,CreditZ
	move.l	#RampGreen,CreditRamp
	move.w	#75,Timer
.loop5
	bsr.w	WaitVblank
	bsr.w	DrawCredit
	move.w	Timer(pc),d0
	subi.w	#80,d0
	neg.w	d0
	lsr.w	#6,d0
	add.w	d0,d0
	sub.w	d0,ObjRwo+8
	subq.w	#1,Timer
	bne.s	.loop5
	move.w	#12,ObjRwo+6
	move.w	#10,ObjRwo+10
	move.w	#300,Timer
.loop6
	bsr.w	WaitVblank
	bsr.w	DrawCredit
	move.w	Timer(pc),d0
	subi.w	#300,d0
	neg.w	d0
	lsr.w	#4,d0
	add.w	d0,CreditZ
	subq.w	#1,Timer
	bne.s	.loop6
; "S.L.L"
	move.w	#12,CreditNumber
	move.w	#90,CreditZ
	move.l	#RampYellow,CreditRamp
	move.w	#75,Timer
.loop7
	bsr.w	WaitVblank
	bsr.w	DrawCredit
	move.w	Timer(pc),d0
	subi.w	#80,d0
	neg.w	d0
	lsr.w	#6,d0
	add.w	d0,d0
	add.w	d0,ObjSll+8
	add.w	d0,ObjSll+10
	subq.w	#1,Timer
	bne.s	.loop7
	subq.w	#8,ObjSll+10
	move.w	#10,ObjRwo+6			; a slip in the original: should be ObjSll+6
	move.w	#300,Timer
.loop8
	bsr.w	WaitVblank
	bsr.w	DrawCredit
	move.w	Timer(pc),d0
	subi.w	#300,d0
	neg.w	d0
	lsr.w	#4,d0
	add.w	d0,CreditZ
	subq.w	#1,Timer
	bne.s	.loop8
	WAITBLIT
	move.w	#$400,DMACON(a6)		; disable BLITTER-NASTY
	rts

	include	"copper/credits.s"

*----------------------------------------------------------------------
* Clear both screens and convert the point numbers of the objects to offsets.
*----------------------------------------------------------------------
InitCredits:
	lea	EdgeFlags,a0
	lea	$64d2(a0),a1
.loop
	clr.l	(a0)+
	cmp.l	a1,a0
	bcs.s	.loop
	lea	CreditObjects(pc),a1
	move.w	#$8000,d2
.loop2
	move.l	(a1)+,a0
	lea	$c(a0),a0
.loop3
	cmp.w	(a0)+,d2
	beq.s	.skip
	move.w	-2(a0),d0
	add.w	d0,d0
	add.w	d0,d0
	move.w	d0,-2(a0)
	bra.s	.loop3
.skip
	move.w	(a0)+,d0
	bra.s	.skip2
.loop4
	move.w	(a0),d1
	lsl.w	#2,d1
	move.w	d1,(a0)+
.skip2
	dbf	d0,.loop4
	cmp.w	(a0),d2
	bne.s	.skip
	tst.l	(a1)
	bpl.s	.loop2
	rts

*----------------------------------------------------------------------
* Draw one frame.
*----------------------------------------------------------------------
DrawCredit:
	move.l	CreditScreenH(pc),a0
; clear only the rectangle used by the previous picture of this buffer
	movem.w	OldBox(pc),d0-d3
	sub.w	d1,d3
	blt.w	DrawObject
	lsl.w	#6,d3
	mulu.w	#44,d1
	sub.w	d0,d2
	lsr.w	#3,d0
	add.w	d0,d1
	add.w	d1,a0
	lsr.w	#4,d2
	addq.w	#2,d2
	add.w	d2,d3
	add.w	d2,d2
	subi.w	#44,d2
	neg.w	d2
	WAITBLIT
	move.l	a0,BLTDPTH(a6)
	move.w	d2,BLTDMOD(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.w	d3,BLTSIZE(a6)

DrawObject:
* this frame's box becomes the next one to clear
	movem.w	BoxXMin(pc),d0-d3
	movem.w	d0-d3,OldBox
	lea	CreditObjects(pc),a4
	add.w	CreditNumber(pc),a4
	move.l	(a4),a4
	lea	SineTable,a0			; sine, cosine = sine + $200
	move.l	a0,a1
	move.l	a0,a5
	add.w	(a4)+,a0
	add.w	(a4)+,a1
	add.w	(a4)+,a5
	addq.w	#6,a4
	lea	ObjPoints,a2
	lea	BoxXMin(pc),a3
	move.l	#$7fff7fff,(a3)			; xmin, ymin = 32767
	clr.l	4(a3)
	movem.w	CreditX(pc),d5-d7		; centre x, centre y, distance
; rotate around three axes; every object is flat, z = 400
.loop
	movem.w	(a4)+,d0-d1
	move.w	#400,d2
	move.w	d2,d3
	move.w	d1,d4
	muls.w	$200(a0),d1
	muls.w	$200(a0),d2
	muls.w	(a0),d3
	muls.w	(a0),d4
	sub.l	d3,d1
	add.l	d4,d2
; swap + double = fast division by 32768
	swap	d1
	swap	d2
	add.w	d1,d1
	add.w	d2,d2
	move.w	d1,-$12e(a2)
	move.w	d2,d3
	move.w	d0,d4
	muls.w	$200(a1),d0
	muls.w	$200(a1),d2
	muls.w	(a1),d3
	muls.w	(a1),d4
	sub.l	d3,d0
	add.l	d4,d2
	swap	d0
	swap	d2
	add.w	d0,d0
	add.w	d2,d2
	move.w	d0,d3
	move.w	d1,d4
	muls.w	$200(a5),d1
	muls.w	$200(a5),d0
	muls.w	(a5),d3
	muls.w	(a5),d4
	sub.l	d3,d1
	add.l	d4,d0
	swap	d1
	swap	d0
	add.w	d0,d0
	add.w	d1,d1
	addi.w	#50,d1
	move.w	d2,-$130(a2)
; perspective: x * 16 / (z/16 + distance)
	asr.w	#4,d2
	add.w	d7,d2
	asl.w	#4,d0
	asl.w	#4,d1
	ext.l	d0
	ext.l	d1
	divs.w	d2,d0
	divs.w	d2,d1
	add.w	d5,d0
	add.w	d6,d1
; bounding box
	cmp.w	(a3)+,d0
	bge.s	.skip
	move.w	d0,-2(a3)
.skip
	cmp.w	(a3)+,d1
	bge.s	.skip2
	move.w	d1,-2(a3)
.skip2
	cmp.w	(a3)+,d0
	ble.s	.skip3
	move.w	d0,-2(a3)
.skip3
	cmp.w	(a3)+,d1
	ble.s	.skip4
	move.w	d1,-2(a3)
.skip4
	subq.w	#8,a3
	move.w	d0,(a2)+
	move.w	d1,(a2)+
	cmpi.w	#$8000,(a4)
	bne.w	.loop
	addq.w	#2,a4				; skip the $8000 marker
	move.l	#$ffff8000,BLTBDAT(a6)		; texture = solid, A = single pixel
	move.w	#$2c,BLTCMOD(a6)
	move.l	CreditScreenH(pc),a5
	lea	ObjPoints,a0
	lea	EdgeFlags,a3
; draw the outlines of all the polygons with XOR lines
.loop2
	move.w	(a4)+,d5
	move.w	(a4),-(sp)
	subq.w	#2,d5
.loop3
	move.w	(a4)+,d4
	movem.w	0(a0,d4.w),d0-d1
	move.w	(a4),d4
	movem.w	0(a0,d4.w),d2-d3
	bsr.w	ClipDrawLine
	dbf	d5,.loop3			; next edge
; close the polygon
	move.w	(a4),d4
	movem.w	0(a0,d4.w),d0-d1
	move.w	(sp)+,d4
	movem.w	0(a0,d4.w),d2-d3
	bsr.w	ClipDrawLine
	addq.w	#2,a4
	tst.w	(a4)
	bpl.s	.loop2
; patch the right border for the fill
	cmpi.w	#$7fff,BoxXMin
	beq.w	.skip8
	cmpi.w	#351,BoxXMax
	blt.s	.skip6
	add.w	#43,a5
	move.w	BoxYMin(pc),d0
	add.w	d0,a3
	move.w	d0,d7
	moveq	#44,d1
	mulu.w	d1,d0
	add.w	d0,a5
	sub.w	BoxYMax(pc),d7
	neg.w	d7
	moveq	#0,d0
	moveq	#1,d2
; every EdgeFlags toggle means that a polygon edge left the screen
.loop4
	tst.b	(a3)+
	beq.s	.skip5
	not.b	-1(a3)
	eor.b	d2,d0
.skip5
	eor.b	d0,(a5)				; set the last pixel of the line
	add.w	d1,a5
	dbf	d7,.loop4
	move.l	CreditScreenH(pc),a5
; fill the bounding box with a single descending blit
.skip6
	movem.w	BoxXMin(pc),d0-d3
	sub.w	d3,d1
	bgt.s	.skip8
	neg.w	d1
	subq.w	#1,d3
	mulu.w	#44,d3
	add.w	d3,a5
	move.w	d2,d3
	asr.w	#3,d3
	add.w	d3,a5
	sub.w	d0,d2
	asr.w	#4,d2
	tst.w	d0
	beq.s	.skip7
	addq.w	#1,d2
.skip7
	addq.w	#1,d2
	asl.w	#6,d1
	add.w	d2,d1
	add.w	d2,d2
	subi.w	#44,d2
	neg.w	d2
	WAITBLIT
	move.l	#$9f00012,BLTCON0(a6)		; copy with exclusive fill, descending
	move.w	d2,BLTAMOD(a6)
	move.w	d2,BLTDMOD(a6)
	move.l	a5,BLTAPTH(a6)
	move.w	a5,BLTDPTL(a6)
	move.w	d1,BLTSIZE(a6)
; add the rotation speeds
.skip8
	lea	CreditObjects(pc),a0
	add.w	CreditNumber(pc),a0
	move.l	(a0),a0
	move.w	6(a0),d0
	move.w	8(a0),d1
	move.w	$a(a0),d2
	add.w	d0,(a0)+
	add.w	d1,(a0)+
	add.w	d2,(a0)+
	move.w	#2046,d0
	and.w	d0,-(a0)
	and.w	d0,-(a0)
	and.w	d0,-(a0)
; depth shading: compare two points of the object
	lea	ObjDepths,a1
	lea	ShadePoints(pc),a0
	move.w	CreditNumber(pc),d1
	movem.w	0(a0,d1.w),d1/d3
	movem.w	0(a1,d1.w),d0/d2
	movem.w	0(a1,d3.w),d1/d3
	sub.w	d1,d0
	bpl.s	.skip9
	neg.w	d0
.skip9
	sub.w	d3,d2
	bpl.s	.skip10
	neg.w	d2
.skip10
	lsr.w	#6,d0
	ext.l	d2
	divu.w	#6,d2
	subi.w	#68,d2
	neg.w	d2
	add.w	d2,d0
	neg.w	d0
	addi.w	#33,d0
	add.w	d0,d0
	bpl.s	.skip11
	moveq	#0,d0
.skip11
	cmpi.w	#66,d0
	ble.s	.skip12
	moveq	#66,d0
.skip12
	move.l	CreditRamp(pc),a0
	move.w	0(a0,d0.w),CredColour		; patch the copper list
; swap the two screens
	move.w	#$31d8,d0
	eor.w	d0,CreditScreenL
	eor.w	d0,CredBplPtrL
	rts
CreditRamp:					; 34 colours from dark to bright
	dc.l	RampMagenta

ClipOutLeft:
	clr.w	BoxXMin
	bra.w	ClipLineDone

ClipOutRight:
	move.w	#351,BoxXMax
	bra.w	ClipLineDone

ClipOutTop:
	clr.w	BoxYMin
	bra.w	ClipLineDone

ClipOutBottom:
	move.w	#289,BoxYMax
	bra.w	ClipLineDone

*----------------------------------------------------------------------
* Clip a line to the 352x290 screen, draw it.  Parts that are cut off at the
* right border toggle EdgeFlags, because the fill needs an edge there.
* d0,d1 - d2,d3 = end points, a5 = screen, a3 = EdgeFlags
*----------------------------------------------------------------------
ClipDrawLine:
	move.w	d5,-(sp)
	cmp.w	d1,d3
	ble.s	.skip
	exg	d0,d2
	exg	d1,d3
.skip
	cmpi.w	#351,d0
	ble.s	.skip2
	cmpi.w	#351,d2
	bgt.w	ClipOutRight
.skip2
	tst.w	d0
	bge.s	.skip4
	tst.w	d2
	blt.w	ClipOutLeft
	cmp.w	d1,d3
	bne.s	.skip3
	move.w	d3,d4
	bra.s	.skip4
.skip3
	moveq	#0,d4
	bsr.w	ClipX
	moveq	#0,d0
	move.w	d4,d1
	clr.w	BoxXMin
.skip4
	tst.w	d2
	bge.s	.skip7
	cmp.w	d1,d3
	bne.s	.skip5
	move.w	d1,d4
	bra.s	.skip6
.skip5
	moveq	#0,d4
	bsr.w	ClipX
.skip6
	moveq	#0,d2
	move.w	d4,d3
	clr.w	BoxXMin
.skip7
	cmpi.w	#351,d0
	ble.s	.skip10
	cmp.w	d1,d3
	bne.s	.skip8
	move.w	d3,d4
	bra.s	.skip9
.skip8
	move.w	#351,d4
	bsr.w	ClipX
.skip9
	move.w	#351,d0
	move.w	d4,d1
	move.w	d0,BoxXMax
	bra.s	.skip13
.skip10
	cmpi.w	#351,d2
	ble.w	.skip15
	cmp.w	d1,d3
	bne.s	.skip11
	move.w	d1,d4
	bra.s	.skip12
.skip11
	move.w	#351,d4
	bsr.w	ClipX
.skip12
	move.w	#351,d2
	move.w	d4,d3
	move.w	d2,BoxXMax
.skip13
	cmpi.w	#289,d4
	bgt.s	.skip15
	tst.w	d4
	bge.s	.skip14
	moveq	#0,d4
.skip14
	not.b	0(a3,d4.w)
.skip15
	tst.w	d1
	blt.w	ClipOutTop
	cmpi.w	#289,d3
	bgt.w	ClipOutBottom
	tst.w	d3
	bge.s	.skip18
	cmp.w	d0,d2
	bne.s	.skip16
	move.w	d0,d4
	bra.s	.skip17
.skip16
	moveq	#0,d4
	bsr.w	ClipY
.skip17
	moveq	#0,d3
	clr.w	BoxYMin
	move.w	d4,d2
.skip18
	cmpi.w	#289,d1
	ble.s	.skip21
	cmp.w	d0,d2
	bne.s	.skip19
	move.w	d2,d4
	bra.s	.skip20
.skip19
	move.w	#289,d4
	bsr.w	ClipY
.skip20
	move.w	#289,d1
	move.w	d1,BoxYMax
; draw: one pixel per line (SING) so that area fill works
.skip21
	cmp.w	d1,d3
	beq.w	ClipLineDone			; horizontal lines are not needed
	move.l	a5,a2
	moveq	#15,d4
	and.w	d2,d4
	sub.w	d3,d1				; the last line is left out
	subq.w	#1,d1
	blt.w	ClipLineDone
	mulu.w	#44,d3
	add.w	d3,a2
; find the octant
	moveq	#3,d7
	sub.w	d2,d0
	bmi.s	.skip22
	cmp.w	d0,d1
	bmi.s	.skip24
	exg	d1,d0
	bra.s	.skip26
.skip22
	neg.w	d0
	cmp.w	d0,d1
	bmi.s	.skip23
	exg	d1,d0
	bra.s	.skip25
.skip23
	addq.w	#4,d7
.skip24
	addq.w	#8,d7
.skip25
	addq.w	#8,d7
.skip26
	add.w	d1,d1
	asr.w	#3,d2
	add.w	d2,a2
	move.w	d1,d2
	ror.w	#4,d4
	ori.w	#$b4a,d4			; A+C->D, XOR
	swap	d7
	move.w	d4,d7
	swap	d7
	move.w	d0,d6
	asl.w	#6,d6
	addi.w	#66,d6
	sub.w	d0,d2
	bge.s	.skip27
	ori.b	#$40,d7				; SIGN bit
.skip27
	sub.w	d2,d0
	neg.w	d0
	WAITBLIT
	move.w	d1,BLTBMOD(a6)
	move.w	d0,BLTAMOD(a6)
	move.l	d7,BLTCON0(a6)
	move.l	a2,BLTCPTH(a6)
	move.l	a2,BLTDPTH(a6)
	move.w	d2,BLTAPTL(a6)
	move.w	d6,BLTSIZE(a6)

ClipLineDone:
	move.w	(sp)+,d5
	rts

*----------------------------------------------------------------------
* y at x = d4:  d4 = y1 + (x - x1) * (y2 - y1) / (x2 - x1)
*----------------------------------------------------------------------
ClipX:
	move.w	d2,d5
	move.w	d3,d6
	sub.w	d1,d6
	sub.w	d0,d4
	sub.w	d0,d5
	bne.s	.skip
	move.w	d1,d4
	rts
.skip
	muls.w	d6,d4
	divs.w	d5,d4
	add.w	d1,d4
	rts

*----------------------------------------------------------------------
* x at y = d4
*----------------------------------------------------------------------
ClipY:
	move.w	d2,d5
	move.w	d3,d6
	sub.w	d0,d5
	sub.w	d1,d4
	sub.w	d1,d6
	bne.s	.skip
	move.w	d0,d4
	rts
.skip
	muls.w	d5,d4
	divs.w	d6,d4
	add.w	d0,d4
	rts
BoxXMin:					; bounding box of the current picture
	dc.w	$0000
BoxYMin:
	dc.w	$0000
BoxXMax:
	dc.w	$0000
BoxYMax:
	dc.w	$0000
OldBox:						; and of the previous one
	ds.w	4
CreditScreenH:					; address of the hidden screen
	dc.w	$0007
CreditScreenL:
	dc.w	$0000
ShadePoints:					; the two points compared for the shading
	dc.w	48,216
	dc.w	28,240
	dc.w	0,144
	dc.w	24,156
CreditNumber:					; 0,4,8,12
	dc.w	$0004
CreditObjects:
	dc.l	ObjVention
	dc.l	ObjLaxity
	dc.l	ObjRwo
	dc.l	ObjSll
	dc.l	$ffffffff
CreditX:
	dc.w	$00b0
CreditY:
	dc.w	$0091
CreditZ:
	dc.w	$0098
