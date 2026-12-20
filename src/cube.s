*----------------------------------------------------------------------
* src/cube.s - filled cube with vector objects on its faces
* A vector object INSIDE a vector object: two faces of the cube show another
* rotating object (a small cube on one, a pyramid on the opposite one).  Its
* points are rotated and projected to two dimensions, and the result is used as
* a set of points lying on the face, which is then rotated with the big cube.
* All of it in one frame (50 frames per second).
*----------------------------------------------------------------------

ShowCube:
	lea	ChipScreen,a0
.loop
	clr.l	(a0)+
	cmp.l	#CubeScreenEnd,a0
	bcs.s	.loop
; point numbers -> offsets
	lea	CubeObject(pc),a0
.loop2
	cmpi.w	#$8000,(a0)+
	bne.s	.loop2
.loop3
	move.w	(a0)+,d0
	addq.l	#2,a0
	bra.s	.skip
.loop4
	move.w	(a0),d1
	lsl.w	#2,d1
	move.w	d1,(a0)+
.skip
	dbf	d0,.loop4
	cmpi.w	#$8000,(a0)
	bne.s	.loop3
	move.w	#$8400,DMACON(a6)		; enable BLITTER-NASTY
	move.l	#CopCube,d0
	bsr.w	SetPartCopper
.loop5
	bsr.w	WaitVblank
	bsr.w	DrawCube
; fly in along a parabola
	move.l	CubeSpeed(pc),d0
	add.l	d0,CubeY
	move.l	d0,d1
	lsl.l	#4,d0
	lsl.l	#2,d1
	add.l	d1,d0
	add.l	d0,CubeZ
	addi.l	#3808,CubeSpeed
	tst.w	CubeSpeed
	bne.s	.loop5
	move.w	#500,Timer			; show it for 10 seconds
.loop6
	bsr.w	WaitVblank
	bsr.w	DrawCube
	subq.w	#1,Timer
	bne.s	.loop6
.loop7
	bsr.w	WaitVblank
	bsr.w	DrawCube
; fly out
	move.l	CubeSpeed(pc),d0
	sub.l	d0,CubeY
	move.l	d0,d1
	lsl.l	#4,d0
	lsl.l	#1,d1
	add.l	d1,d0
	add.l	d0,CubeZ
	addi.l	#$b00,CubeSpeed
	cmpi.w	#-20,CubeY
	bgt.s	.loop7
	WAITBLIT
	move.w	#$400,DMACON(a6)		; disable BLITTER-NASTY
	rts
CubeSpeed:
	dc.l	$fffd2000

	include	"copper/cube.s"

*----------------------------------------------------------------------
* One frame: swap, clear, rotate, project, draw, fill.
*----------------------------------------------------------------------
DrawCube:
	move.w	#$4410,d0
	eor.w	d0,CubeScreenL
	lea	CubeBplL(pc),a0
	eor.w	d0,(a0)
	move.w	(a0),d0
	addi.w	#44,d0
	move.w	d0,8(a0)
	addi.w	#44,d0
	move.w	d0,$10(a0)
; bounding box empty?
	cmpi.l	#$15f0085,OldBox
	bhi.w	DrawObject
	movem.w	OldBox(pc),d0-d3
	move.l	CubeScreenH(pc),a0
	sub.w	d1,d3
	ble.s	.project
; clear the box of the previous picture (3 planes at once)
	mulu.w	#132,d1
	add.w	d1,a0
	sub.w	d0,d2
	ble.s	.project
	asr.w	#3,d0
	add.w	d0,a0
	asr.w	#4,d2
	addq.w	#2,d2
	move.w	d0,d1
	lsr.w	#1,d1
	mulu.w	#3,d3
	lsl.w	#6,d3
	add.w	d2,d3
	add.w	d2,d2
	subi.w	#44,d2
	neg.w	d2
	move.l	a0,BLTDPTH(a6)
	move.w	d2,BLTDMOD(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.w	d3,BLTSIZE(a6)

.project:
	movem.w	BoxXMin(pc),d0-d3
	movem.w	d0-d3,OldBox
; sine and cosine of the angles
	lea	CubeObject(pc),a4
	lea	SineTable,a0
	lea	$200(a0),a2
	movem.w	(a4)+,d0-d2
	lea	CubeSinCos(pc),a1
	move.w	0(a0,d0.w),(a1)+
	move.w	0(a2,d0.w),(a1)+
	move.w	0(a0,d1.w),(a1)+
	move.w	0(a2,d1.w),(a1)+
	move.w	0(a0,d2.w),(a1)+
	move.w	0(a2,d2.w),(a1)
	lea	CubeSinCos(pc),a0
	lea	CubeSinCos2(pc),a1
	lea	CubeSinCos3(pc),a5
	addq.w	#6,a4
	lea	ObjPoints,a2
	lea	BoxXMin(pc),a3
	move.l	#$15f0084,(a3)
	clr.w	4(a3)
	movem.w	CubeX(pc),d5-d6
	move.l	CubeZInner(pc),d7
; first set of points: the cube itself
.loop
	movem.w	(a4)+,d0-d2
	bsr.w	Rotate
	asr.w	#4,d2
	add.w	d7,d2
	ext.l	d0
	ext.l	d1
	asl.l	#4,d0
	asl.l	#4,d1
	divs.w	d2,d0
	divs.w	d2,d1
	add.w	d5,d0
	add.w	d6,d1
	cmp.w	(a3),d0
	bge.s	.skip
	move.w	d0,(a3)
.skip
	cmp.w	4(a3),d0
	ble.s	.skip2
	move.w	d0,4(a3)
.skip2
	cmp.w	2(a3),d1
	bge.s	.skip3
	move.w	d1,2(a3)
.skip3
	cmp.w	6(a3),d1
	ble.s	.skip4
	move.w	d1,6(a3)
.skip4
	move.w	d0,(a2)+
	move.w	d1,(a2)+
	cmpi.w	#$8100,(a4)
	bne.w	.loop
	addq.w	#2,a4
; second set: the small cube.  Rotate and project it..
.loop2
	movem.w	(a4)+,d0-d2
	bsr.w	Rotate
	asr.w	#5,d2
	swap	d7
	add.w	d7,d2
	ext.l	d0
	ext.l	d1
	asl.l	#5,d0
	asl.l	#5,d1
	divs.w	d2,d0
	divs.w	d2,d1
	neg.w	d0
	move.w	#-400,d2			; ..put the 2D result on the face z = -400..
	bsr.w	Rotate				; ..and rotate it again with the big cube
	asr.w	#4,d2
	swap	d7
	add.w	d7,d2
	ext.l	d0
	ext.l	d1
	asl.l	#4,d0
	asl.l	#4,d1
	divs.w	d2,d0
	divs.w	d2,d1
	add.w	d5,d0
	add.w	d6,d1
	move.w	d0,(a2)+
	move.w	d1,(a2)+
	cmpi.w	#$8100,(a4)
	bne.s	.loop2
	addq.w	#2,a4
; third set: the pyramid, same method on the opposite face
.loop3
	movem.w	(a4)+,d0-d2
	bsr.w	Rotate
	asr.w	#5,d2
	swap	d7
	add.w	d7,d2
	ext.l	d0
	ext.l	d1
	asl.l	#5,d0
	asl.l	#5,d1
	divs.w	d2,d0
	divs.w	d2,d1
	neg.w	d0
	move.w	#400,d2				; z = +400
	bsr.w	Rotate
	asr.w	#4,d2
	swap	d7
	add.w	d7,d2
	ext.l	d0
	ext.l	d1
	asl.l	#4,d0
	asl.l	#4,d1
	divs.w	d2,d0
	divs.w	d2,d1
	add.w	d5,d0
	add.w	d6,d1
	move.w	d0,(a2)+
	move.w	d1,(a2)+
	cmpi.w	#$8000,(a4)
	bne.s	.loop3
	addq.w	#2,a4
; draw
	move.l	#$ffff8000,BLTBDAT(a6)
	move.w	#$84,BLTCMOD(a6)
	lea	ObjPoints,a0
	lea	FaceFlags(pc),a1
	clr.l	(a1)

.face:
* faces of the inner objects are only drawn if their side of the cube is visible
	btst.b	#4,3(a4)
	beq.s	.skip6
	btst.b	#5,3(a4)
	beq.s	.skip5
	tst.b	(a1)
	bne.w	.skipface
	tst.b	2(a1)
	beq.w	.skipface
	bra.s	.skip6
.skip5
	tst.b	(a1)
	beq.w	.skipface
; hidden face removal
.skip6
	movem.w	4(a4),d4-d6
	movem.w	0(a0,d5.w),d0-d1
	movem.w	0(a0,d6.w),d2-d3
	sub.w	0(a0,d4.w),d0
	sub.w	2(a0,d4.w),d1
	sub.w	0(a0,d4.w),d2
	sub.w	2(a0,d4.w),d3
	muls.w	d0,d3
	muls.w	d1,d2
	sub.l	d2,d3
	bge.s	.skipface
	tst.b	1(a1)
	bne.s	.skip7
	st	0(a1)
.skip7
	tst.b	3(a1)
	bne.s	.skip8
	st	2(a1)
.skip8
	move.w	(a4)+,d5
	move.w	(a4)+,PlaneMask			; bitplanes to draw in = colour
	subq.w	#2,d5
	move.w	(a4),-(sp)

.edge:
	move.w	(a4)+,d4
	movem.w	0(a0,d4.w),d0-d1
	move.w	(a4),d4
	movem.w	0(a0,d4.w),d2-d3
	bsr.w	CubeLine
	dbf	d5,.edge
	move.w	(a4)+,d4
	movem.w	0(a0,d4.w),d0-d1
	move.w	(sp)+,d4
	movem.w	0(a0,d4.w),d2-d3
	bsr.w	CubeLine
	bra.s	.nextface

.skipface:
	move.w	(a4)+,d0
	add.w	d0,d0
	addq.w	#2,a4
	add.w	d0,a4

.nextface:
	tst.b	1(a1)
	sne	3(a1)
	st	1(a1)
	cmpi.w	#$8000,(a4)
	bne.w	.face
; fill the bounding box
	cmpi.l	#$15f0085,BoxXMin
	bhi.w	.rotate
	tst.w	BoxYMin
	bge.s	.skip9
	clr.w	BoxYMin
.skip9
	cmpi.w	#149,BoxYMax
	ble.w	.skip10
	move.w	#149,BoxYMax
.skip10
	move.l	CubeScreenH(pc),a5
	lea	-$2c(a5),a5
	movem.w	BoxXMin(pc),d0-d3
	move.w	d3,d4
	mulu.w	#132,d4
	add.w	d4,a5
	moveq	#0,d4
	move.w	d2,d4
	asr.w	#3,d4
	add.l	d4,a5
	sub.w	d0,d2
	ble.s	.rotate
	asr.w	#4,d2
	tst.w	d0
	beq.s	.skip11
	addq.w	#1,d2
.skip11
	addq.w	#1,d2
	sub.w	d1,d3
	ble.s	.rotate
	mulu.w	#3,d3
	asl.w	#6,d3
	add.w	d2,d3
	add.w	d2,d2
	subi.w	#44,d2
	neg.w	d2
	WAITBLIT
	move.l	#$9f00012,BLTCON0(a6)		; exclusive fill, descending, 3 planes at once
	move.w	d2,BLTAMOD(a6)
	move.w	d2,BLTDMOD(a6)
	move.l	a5,BLTAPTH(a6)
	move.l	a5,BLTDPTH(a6)
	move.w	d3,BLTSIZE(a6)

.rotate:
	lea	CubeObject(pc),a4
	movem.w	6(a4),d0-d2
	add.w	d0,(a4)+
	add.w	d1,(a4)+
	add.w	d2,(a4)
	move.w	#2046,d0
	and.w	d0,(a4)
	and.w	d0,-(a4)
	and.w	d0,-(a4)
; colours 1-3 depend on which of the two objects is visible
	lea	CubeColours(pc),a0
	move.b	4(a1),d0
	move.b	(a1),4(a1)
	tst.b	d0
	bne.s	.skip12
	move.w	#246,2(a0)
	move.w	#212,6(a0)
	move.w	#162,$a(a0)
	rts
.skip12
	move.w	#3341,2(a0)
	move.w	#3855,6(a0)
	move.w	#2570,$a(a0)
	rts
FaceFlags:
	ds.w	3

*----------------------------------------------------------------------
* Rotate d0,d1,d2 around three axes; a0,a1,a5 point to the sine pairs
*----------------------------------------------------------------------
Rotate:
	move.w	d2,d3
	move.w	d1,d4
	muls.w	(a0)+,d1
	muls.w	(a0),d3
	muls.w	(a0),d4
	muls.w	-(a0),d2
	sub.l	d3,d1
	add.l	d4,d2
	swap	d1
	swap	d2
	add.w	d1,d1
	add.w	d2,d2
	move.w	d2,d3
	move.w	d0,d4
	muls.w	(a1)+,d0
	muls.w	(a1),d3
	muls.w	(a1),d4
	muls.w	-(a1),d2
	sub.l	d3,d0
	add.l	d4,d2
	swap	d0
	swap	d2
	add.w	d0,d0
	add.w	d2,d2
	move.w	d0,d3
	move.w	d1,d4
	muls.w	(a5)+,d1
	muls.w	(a5),d3
	muls.w	(a5),d4
	muls.w	-(a5),d0
	sub.l	d3,d1
	add.l	d4,d0
	swap	d1
	swap	d0
	add.w	d0,d0
	add.w	d1,d1
	rts

CubeOutTop:
	clr.w	BoxYMin
	bra.w	CubeLineDone

CubeOutBottom:
	move.w	#132,BoxYMax
	bra.w	CubeLineDone

*----------------------------------------------------------------------
* Clip vertically and draw the line in the planes given by PlaneMask.
*----------------------------------------------------------------------
CubeLine:
	move.w	d5,-(sp)
	cmp.w	d1,d3
	ble.w	.skip
	exg	d0,d2
	exg	d1,d3
.skip
	tst.w	d1
	blt.w	CubeOutTop
	cmpi.w	#132,d3
	bgt.w	CubeOutBottom
	tst.w	d3
	bge.w	.skip4
	cmp.w	d0,d2
	bne.s	.skip2
	move.w	d0,d4
	bra.s	.skip3
.skip2
	moveq	#0,d4
	bsr.w	ClipY
.skip3
	moveq	#0,d3
	clr.w	BoxYMin
	move.w	d4,d2
.skip4
	cmpi.w	#132,d1
	ble.w	.skip7
	cmp.w	d0,d2
	bne.s	.skip5
	move.w	d2,d4
	bra.s	.skip6
.skip5
	move.w	#132,d4
	bsr.w	ClipY
.skip6
	move.w	#132,d1
	move.w	d1,BoxYMax
	move.w	d4,d0
.skip7
	sub.w	d3,d1
	subq.w	#1,d1
	blt.w	CubeLineDone
	move.l	CubeScreenH(pc),a2
	moveq	#15,d4
	and.w	d2,d4
	mulu.w	#132,d3
	add.w	d3,a2
	moveq	#3,d7
	sub.w	d2,d0
	bmi.s	.skip8
	cmp.w	d0,d1
	bmi.s	.skip10
	exg	d1,d0
	bra.s	.skip12
.skip8
	neg.w	d0
	cmp.w	d0,d1
	bmi.s	.skip9
	exg	d1,d0
	bra.s	.skip11
.skip9
	addq.w	#4,d7
.skip10
	addq.w	#8,d7
.skip11
	addq.w	#8,d7
.skip12
	add.w	d1,d1
	asr.w	#3,d2
	add.w	d2,a2
	move.w	d1,d2
	ror.w	#4,d4
	ori.w	#$b4a,d4
	swap	d4
	or.l	d4,d7
	move.w	d0,d6
	asl.w	#6,d6
	addi.w	#66,d6
	sub.w	d0,d2
	bge.s	.skip13
	ori.b	#$40,d7
.skip13
	sub.w	d2,d0
	neg.w	d0
	WAITBLIT
	move.w	d1,BLTBMOD(a6)
	move.w	d0,BLTAMOD(a6)
	move.w	PlaneMask(pc),d0
	btst.l	#0,d0
	beq.s	.skip14
	move.l	d7,BLTCON0(a6)
	move.l	a2,BLTCPTH(a6)
	move.l	a2,BLTDPTH(a6)
	move.w	d2,BLTAPTL(a6)
	move.w	d6,BLTSIZE(a6)
.skip14
	add.w	#44,a2
	btst.l	#1,d0
	beq.s	.skip15
	WAITBLIT
	move.l	d7,BLTCON0(a6)
	move.l	a2,BLTCPTH(a6)
	move.l	a2,BLTDPTH(a6)
	move.w	d2,BLTAPTL(a6)
	move.w	d6,BLTSIZE(a6)
.skip15
	add.w	#44,a2
	btst.l	#2,d0
	beq.s	CubeLineDone
	WAITBLIT
	move.l	d7,BLTCON0(a6)
	move.l	a2,BLTCPTH(a6)
	move.l	a2,BLTDPTH(a6)
	move.w	d2,BLTAPTL(a6)
	move.w	d6,BLTSIZE(a6)

CubeLineDone:
	move.w	(sp)+,d5
	rts
PlaneMask:					; bit n = draw in bitplane n
	dc.w	$0000
CubeScreenH:
	dc.w	$0007
CubeScreenL:
	dc.w	$0000
CubeSinCos:
	dc.l	0
CubeSinCos2:
	dc.l	0
CubeSinCos3:
	dc.l	0
CubeX:
	dc.w	$00b0
CubeY:						; 16.16 fixed point
	dc.l	$00880000
CubeZInner:					; distance of the small objects (they are nearer)
	dc.w	$ffc4
CubeZ:						; 16.16 fixed point
	dc.l	$06180000

	include	"copper/blank.s"
