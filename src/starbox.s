*----------------------------------------------------------------------
* src/starbox.s - "STARBOX": dots moving on the faces of a cube
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Every visible face shows moving stars in perspective.  Instead of 3D stars
* only two sets of 26 dots exist and are mapped to the visible pairs of sides.
*----------------------------------------------------------------------
ShowStarbox:
	lea	ChipScreen,a1
.loop
	clr.l	(a1)+
	cmp.l	#StarScreenEnd,a1
	bcs.s	.loop
; create StarData: angles, rotation speeds, random dots
	lea	StarData,a0
	clr.l	(a0)+
	move.l	#8,(a0)+
	move.l	#$c000a,(a0)+			; speeds of the z and y,x rotation
	moveq	#25,d1
.loop2
	bsr.w	Random
	andi.w	#$3ff,d0
	subi.w	#$200,d0
	move.w	d0,(a0)+
	bsr.w	Random
	andi.w	#$3ff,d0
	subi.w	#$200,d0
	move.w	d0,(a0)+
	dbf	d1,.loop2
	move.w	#$8100,(a0)+
	moveq	#25,d1
.loop3
	bsr.w	Random
	andi.w	#$3ff,d0
	subi.w	#$200,d0
	move.w	d0,(a0)+
	bsr.w	Random
	andi.w	#$3ff,d0
	subi.w	#$200,d0
	move.w	d0,(a0)+
	dbf	d1,.loop3
	move.w	#$8000,(a0)+
	move.l	#CopStarbox,d0
	bsr.w	SetPartCopper
	move.l	#StarPalette,FadeTarget		; fade the dots in
	move.l	#StarColours,FadeCopper
	move.w	#2,FadeCount
; the main loop measures its own speed: wait a second frame only if needed
.loop4
	bsr.w	WaitVblank
.loop5
	bsr.w	WaitVblank
	clr.w	FrameCount
	bsr.w	DrawStarbox
	addq.b	#1,StarFadeRate
	andi.b	#3,StarFadeRate
	bne.s	.skip
	bsr.w	FadeStep
; fly in, decelerating
.skip
	move.l	StarZSpeed(pc),d0
	sub.l	d0,StarZ
	lsr.l	#4,d0
	add.l	d0,StarX
	subi.l	#$8000,StarZSpeed
	beq.s	.skip2				; speed 0: arrived
	subq.w	#1,FrameCount
	beq.s	.loop5
	bra.s	.loop4
.skip2
	move.l	StarZ(pc),StarZFinal
	move.w	#200,Timer			; stay for 200 turns
	bra.s	.skip3
.loop6
	bsr.w	WaitVblank
.loop7
	bsr.w	WaitVblank
	clr.w	FrameCount
	bsr.w	DrawStarbox
	subq.w	#1,Timer
	beq.s	.skip4
.skip3
	subq.w	#1,FrameCount
	beq.s	.loop7
	bra.s	.loop6
; fly out, accelerating
.skip4
	move.l	#BlackPalette,FadeTarget
	move.w	#40,Timer
	bra.s	.skip5
.loop8
	bsr.w	WaitVblank
.loop9
	bsr.w	WaitVblank
	clr.w	FrameCount
	bsr.w	DrawStarbox
	move.l	StarZSpeed(pc),d0
	add.l	d0,StarZ
	lsr.l	#4,d0
	add.l	d0,StarX
	addi.l	#$8000,StarZSpeed
	cmpi.w	#350,StarX
	bge.s	.skip6
	subq.w	#1,Timer
	bgt.s	.skip5
; fade out
	addq.b	#1,StarFadeRate
	andi.b	#3,StarFadeRate
	bne.s	.skip5
	bsr.w	FadeStep
.skip5
	subq.w	#1,FrameCount
	beq.s	.loop9
	bra.s	.loop8
.skip6
	rts
StarZFinal:
	dc.l	0
StarFadeRate:
	dc.w	$0000
StarZSpeed:
	dc.l	$00340000

	include	"copper/starbox.s"
StarPalette:
	dc.w	$0fff,$0aaf,$066d

*----------------------------------------------------------------------
* One frame: clear, rotate, plot, swap.
*----------------------------------------------------------------------
DrawStarbox:
	eori.w	#$2d60,StarBplL1		; show the other screen
	move.w	StarBplL1(pc),StarBplL2
	addi.w	#44,StarBplL2
	eori.w	#$2d60,StarScreenL
	move.l	StarScreenH(pc),a0
; clear the hidden screen
	WAITBLIT
	move.l	a0,BLTDPTH(a6)
	clr.w	BLTDMOD(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.w	#$212c,BLTSIZE(a6)		; 132 lines x 44 words
	lea	StarData,a4
; sine and cosine of the three angles
	lea	StarSinCos(pc),a0
	lea	4(a0),a1
	lea	4(a1),a5
	lea	SineTable,a2
	lea	$200(a2),a3
	movem.w	(a4)+,d0-d2
	move.w	0(a3,d0.w),(a0)
	move.w	0(a2,d0.w),2(a0)
	move.w	0(a3,d1.w),(a1)
	move.w	0(a2,d1.w),2(a1)
	move.w	0(a3,d2.w),(a5)
	move.w	0(a2,d2.w),2(a5)
	addq.w	#6,a4
	move.w	StarX(pc),d5
	move.w	StarY(pc),a3
	bsr.w	CubeSides
	move.l	a4,StarDots			; start of the dots
; move the first set by 32 units and the second by 20
	moveq	#32,d4
	move.w	#$fe00,d6
	move.w	#$200,d0
	move.w	#$8100,d1
	move.w	#$8000,d2
.loop
	sub.w	d4,(a4)				; next dot
	cmp.w	(a4),d6
	blt.s	.skip
	move.w	d0,(a4)
.skip
	addq.w	#4,a4
	cmp.w	(a4),d1
	bne.s	.skip2
	moveq	#20,d4
	addq.w	#2,a4
.skip2
	cmp.w	(a4),d2
	bne.s	.loop
; visible sides decide which dots are drawn: z = -512 and z = +512
	lea	StarSides(pc),a6
	bsr.w	PlotSides
	neg.w	d6
	bsr.w	PlotSides
	lea	CUSTOM,a6
; rotation
	lea	StarData,a0
	movem.w	6(a0),d0-d2
	add.w	d0,(a0)+
	add.w	d1,(a0)+
	add.w	d2,(a0)
	move.w	#2046,d0
	and.w	d0,(a0)
	and.w	d0,-(a0)
	and.w	d0,-(a0)
	rts

*----------------------------------------------------------------------
* Project 7 corners of the cube and compute the orientation of its six sides
* (z of the cross product of two edges).
*----------------------------------------------------------------------
CubeSides:
	lea	StarCorners(pc),a2
	move.w	#$fe00,d0
	move.w	#$fe00,d1
	move.w	#$fe00,d2
	bsr.w	StarCorner
	move.w	#$200,d0
	move.w	#$fe00,d1
	move.w	#$fe00,d2
	bsr.w	StarCorner
	move.w	#$200,d0
	move.w	#$200,d1
	move.w	#$fe00,d2
	bsr.w	StarCorner
	move.w	#$fe00,d0
	move.w	#$fe00,d1
	move.w	#$200,d2
	bsr.w	StarCorner
	move.w	#$200,d0
	move.w	#$fe00,d1
	move.w	#$200,d2
	bsr.w	StarCorner
	move.w	#$200,d0
	move.w	#$200,d1
	move.w	#$200,d2
	bsr.w	StarCorner
	move.w	#$fe00,d0
	move.w	#$200,d1
	move.w	#$200,d2
	bsr.w	StarCorner
	lea	StarCorners(pc),a2
	lea	StarSides(pc),a6
	movem.w	8(a2),d0-d1
	movem.w	4(a2),d2-d3
	sub.w	0(a2),d0
	sub.w	2(a2),d1
	sub.w	0(a2),d2
	sub.w	2(a2),d3
	muls.w	d0,d3
	muls.w	d1,d2
	sub.l	d2,d3
	move.l	d3,(a6)+
	movem.w	0(a2),d0-d1
	movem.w	4(a2),d2-d3
	sub.w	$10(a2),d0
	sub.w	$12(a2),d1
	sub.w	$10(a2),d2
	sub.w	$12(a2),d3
	muls.w	d0,d3
	muls.w	d1,d2
	sub.l	d2,d3
	move.l	d3,(a6)+
	movem.w	0(a2),d0-d1
	movem.w	$c(a2),d2-d3
	sub.w	$18(a2),d0
	sub.w	$1a(a2),d1
	sub.w	$18(a2),d2
	sub.w	$1a(a2),d3
	muls.w	d0,d3
	muls.w	d1,d2
	sub.l	d2,d3
	move.l	d3,(a6)+
	movem.w	$c(a2),d0-d1
	movem.w	$10(a2),d2-d3
	sub.w	$18(a2),d0
	sub.w	$1a(a2),d1
	sub.w	$18(a2),d2
	sub.w	$1a(a2),d3
	muls.w	d0,d3
	muls.w	d1,d2
	sub.l	d2,d3
	move.l	d3,(a6)+
	movem.w	$18(a2),d0-d1
	movem.w	$14(a2),d2-d3
	sub.w	8(a2),d0
	sub.w	$a(a2),d1
	sub.w	8(a2),d2
	sub.w	$a(a2),d3
	muls.w	d0,d3
	muls.w	d1,d2
	sub.l	d2,d3
	move.l	d3,(a6)+
	movem.w	4(a2),d0-d1
	movem.w	8(a2),d2-d3
	sub.w	$14(a2),d0
	sub.w	$16(a2),d1
	sub.w	$14(a2),d2
	sub.w	$16(a2),d3
	muls.w	d0,d3
	muls.w	d1,d2
	sub.l	d2,d3
	move.l	d3,(a6)+
	rts

*----------------------------------------------------------------------
* Rotate and project the point d0,d1,d2; store the result in (a2)+
*----------------------------------------------------------------------
StarCorner:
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
	asr.w	#3,d2
	add.w	StarZ(pc),d2
	asl.w	#5,d0
	asl.w	#5,d1
	ext.l	d0
	ext.l	d1
	divs.w	d2,d0
	divs.w	d2,d1
	add.w	d5,d0
	add.w	a3,d1
	move.w	d0,(a2)+
	move.w	d1,(a2)+
	rts

*----------------------------------------------------------------------
* Plot the dots on the three sides with the coordinate d6 (+512 or -512).
* The same 52 coordinate pairs are used as (x,y), (x,z) and (y,z).
*----------------------------------------------------------------------
PlotSides:
	move.l	StarScreenH(pc),a2
	tst.l	(a6)+
	bge.w	.side2				; side not visible
	move.l	StarDots(pc),a4
	moveq	#32,d7
.loop
	movem.w	(a4)+,d0-d1
	move.w	d6,d2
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
	asr.w	#3,d2
	add.w	StarZ(pc),d2
	asl.w	#5,d0
	asl.w	#5,d1
	ext.l	d0
	ext.l	d1
	divs.w	d2,d0
	divs.w	d2,d1
	add.w	d5,d0
	add.w	a3,d1
	mulu.w	#88,d1				; two interleaved bitplanes
	move.b	d0,d2
	lsr.w	#3,d0
	add.w	d0,d1
	not.b	d2				; bit number
	bset.b	d2,0(a2,d1.w)			; plot
	cmpi.w	#$8100,(a4)
	bne.s	.skip
	addq.w	#2,a4
	add.w	#44,a2				; second set goes to plane 2
.skip
	cmpi.w	#$8000,(a4)
	bne.w	.loop
	sub.w	#44,a2

.side2:
	tst.l	(a6)+
	bge.w	.side3
	move.l	StarDots(pc),a4
.loop2
	movem.w	(a4)+,d0/d2
	move.w	d6,d1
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
	asr.w	#3,d2
	add.w	StarZ(pc),d2
	asl.w	#5,d0
	asl.w	#5,d1
	ext.l	d0
	ext.l	d1
	divs.w	d2,d0
	divs.w	d2,d1
	add.w	d5,d0
	add.w	a3,d1
	mulu.w	#88,d1
	move.b	d0,d2
	lsr.w	#3,d0
	add.w	d0,d1
	not.b	d2
	bset.b	d2,0(a2,d1.w)
	cmpi.w	#$8100,(a4)
	bne.s	.skip2
	addq.w	#2,a4
	add.w	#44,a2
.skip2
	cmpi.w	#$8000,(a4)
	bne.w	.loop2
	sub.w	#44,a2

.side3:
	tst.l	(a6)+
	bge.w	.skip4
	move.l	StarDots(pc),a4
.loop3
	movem.w	(a4)+,d1-d2
	move.w	d6,d0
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
	asr.w	#3,d2
	add.w	StarZ(pc),d2
	asl.w	#5,d0
	asl.w	#5,d1
	ext.l	d0
	ext.l	d1
	divs.w	d2,d0
	divs.w	d2,d1
	add.w	d5,d0
	add.w	a3,d1
	mulu.w	#88,d1
	move.b	d0,d2
	lsr.w	#3,d0
	add.w	d0,d1
	not.b	d2
	bset.b	d2,0(a2,d1.w)
	cmpi.w	#$8100,(a4)
	bne.s	.skip3
	addq.w	#2,a4
	add.w	#44,a2
.skip3
	cmpi.w	#$8000,(a4)
	bne.w	.loop3
.skip4
	rts
StarSinCos:					; 3 pairs cosine, sine
	ds.w	6
StarDots:					; (also reused as a counter by other parts)
	dc.l	0
StarScreenH:					; hidden screen
	dc.w	$0007
StarScreenL:
	dc.w	$2d60
StarX:						; centre, 16.16 fixed point
	dc.l	$00080000
StarY:
	dc.w	$0042
StarZ:						; distance, 16.16 fixed point
	dc.l	$0c3c0000
StarCorners:
	ds.w	28
StarSides:
	ds.w	12
