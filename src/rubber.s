*----------------------------------------------------------------------
* src/rubber.s - light sourced rubber cube
* The cube is drawn normally, but 31 frames are kept in memory and the copper
* shows each band of 4 lines from another, older frame.  A rotating cube thus
* bends like rubber.  The faces are light sourced and their colours are
* delayed in the copper list in exactly the same way.
*----------------------------------------------------------------------

ShowRubberCube:
	WAITBLIT
	move.w	#$8400,DMACON(a6)		; enable BLITTER-NASTY
	lea	RubberFramesA,a0
	lea	CHIPEND,a1
.loop
	clr.l	(a0)+
	cmp.l	a1,a0
	bcs.s	.loop
	bsr.w	InitRubber
	move.l	#CopRubber,d0
	bsr.w	SetPartCopper
	move.w	#500,Timer
.loop2
	bsr.w	WaitVblank			; 10 seconds
	bsr.w	DrawRubberCube
	bsr.w	LightFaces
	subq.w	#1,Timer
	bne.s	.loop2
	move.w	#200,Timer
; move away, accelerating
.loop3
	bsr.w	WaitVblank
	bsr.w	DrawRubberCube
	bsr.w	LightFaces
	move.w	RubberExitSpeed(pc),d0
	add.w	d0,RubberZ
	addq.w	#1,RubberExitSpeed
	subq.w	#1,Timer
	bne.s	.loop3
	move.w	#$400,DMACON(a6)		; disable BLITTER-NASTY
	rts
RubberExitSpeed:
	dc.w	$0000

	include	"copper/rubber.s"

*----------------------------------------------------------------------
* Build the copper list: 31 bands of 4 lines, each with its own two bitplane
* pointers and three colours.
*----------------------------------------------------------------------
InitRubber:
	move.l	#$7f09fffe,d0			; wait line 127
	move.l	#(BPL1PTH<<16)+$0005,d1
	move.l	#BPL1PTL<<16,d2
	move.l	#(BPL2PTH<<16)+$0005,d3
	move.l	#(BPL2PTL<<16)+$0012,d4
	lea	RubberCopper,a0
	moveq	#30,d5
.loop
	move.l	d0,(a0)+
	move.l	d1,(a0)+
	move.l	d2,(a0)+
	move.l	d3,(a0)+
	move.l	d4,(a0)+
	move.l	#COLOR01<<16,(a0)+
	move.l	#COLOR02<<16,(a0)+
	move.l	#COLOR03<<16,(a0)+
	addi.l	#$4000000,d0
; line 256: the vertical counter of the copper wraps
	cmpi.l	#$109fffe,d0
	bne.s	.skip
	move.l	#$ff09fffe,d0			; wait line 255
.skip
	addi.w	#144,d2
	addi.w	#144,d4
	dbf	d5,.loop
	move.l	d0,(a0)+
	move.l	#(BPLCON0<<16)+$0200,(a0)+
	move.l	#$ffe1fffe,(a0)+		; wait line 255
	move.w	#COP2LCH,(a0)+
	move.w	#(CopLower-Image+ORIGIN)>>16,(a0)+
	move.w	#COP2LCL,(a0)+
	move.w	#(CopLower-Image+ORIGIN)&$ffff,(a0)+
	move.l	#COPJMP2<<16,(a0)+
; addresses of the 31 frame buffers
	lea	RubberBuffers(pc),a0
	moveq	#4,d0
	move.l	#RubberFramesA,d1
.loop2
	move.l	d1,(a0)+
	addi.w	#$1200,d1
	dbf	d0,.loop2
	move.l	#RubberFramesB,d1
	moveq	#12,d0
.loop3
	move.l	d1,(a0)+
	addi.w	#$1200,d1
	dbf	d0,.loop3
	move.l	#ChipScreen,d1
	moveq	#12,d0
.loop4
	move.l	d1,(a0)+
	addi.w	#$1200,d1
	dbf	d0,.loop4
; point numbers -> offsets
	lea	RubberObject,a0
.loop5
	cmpi.w	#$8000,(a0)+
	bne.s	.loop5
.loop6
	move.w	(a0)+,d0
	bra.s	.skip2
.loop7
	move.w	(a0),d1
	lsl.w	#2,d1
	move.w	d1,(a0)+
.skip2
	dbf	d0,.loop7
	cmpi.w	#$8000,(a0)
	bne.s	.loop6
	rts
RubberIndex:
	dc.w	$0000
RubberBuffers:
	ds.w	62

DrawRubberCube:
* clear the oldest buffer
	lea	RubberBuffers(pc),a0
	move.w	RubberIndex(pc),d0
	move.l	0(a0,d0.w),d0
	move.l	d0,VScreenH
	move.l	VScreenH(pc),BLTDPTH(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	clr.w	BLTDMOD(a6)
	move.w	#$2192,BLTSIZE(a6)		; 134 lines x 18 words
	lea	RubberObject(pc),a2
	movem.w	(a2)+,d0-d2			; angles
	bsr.w	MakeMatrix
	addq.w	#6,a2
	lea	Matrix(pc),a0
	lea	BoxXMin(pc),a1
	lea	ObjPoints,a3
	lea	RubberCentre(pc),a4
	move.l	#$7fff7fff,(a1)
	clr.l	4(a1)
	move.w	RubberZ(pc),d7
; rotate with a matrix: 9 multiplications per point
.loop
	movem.w	(a2)+,d0-d2
	movem.w	(a0),d3-d5
	muls.w	d0,d3
	muls.w	d1,d4
	muls.w	d2,d5
	add.l	d5,d4
	add.l	d4,d3
	add.l	d3,d3
	swap	d3
	movem.w	6(a0),d4-d6
	muls.w	d0,d4
	muls.w	d1,d5
	muls.w	d2,d6
	add.l	d6,d5
	add.l	d5,d4
	add.l	d4,d4
	swap	d4
	muls.w	$c(a0),d0
	muls.w	$e(a0),d1
	muls.w	$10(a0),d2
	add.l	d2,d1
	add.l	d1,d0
	add.l	d0,d0
	swap	d0
	asr.w	#3,d0
	add.w	d7,d0
	beq.w	.skip
; perspective
	muls.w	#260,d3
	muls.w	#260,d4
	divs.w	d0,d3
	divs.w	d0,d4
	asr.w	#3,d3
	asr.w	#3,d4
; centre, bounding box
.skip
	add.w	(a4),d3
	add.w	2(a4),d4
	move.w	d3,(a3)+
	move.w	d4,(a3)+
	cmp.w	(a1),d3
	bge.s	.skip2
	move.w	d3,(a1)
.skip2
	cmp.w	2(a1),d4
	bge.s	.skip3
	move.w	d4,2(a1)
.skip3
	cmp.w	4(a1),d3
	ble.s	.skip4
	move.w	d3,4(a1)
.skip4
	cmp.w	6(a1),d4
	ble.s	.skip5
	move.w	d4,6(a1)
.skip5
	cmpi.w	#$8100,(a2)
	bne.w	.loop
	addq.w	#2,a2
; rotate the normals too
.loop2
	movem.w	(a2)+,d0-d2
	movem.w	(a0),d3-d5
	muls.w	d0,d3
	muls.w	d1,d4
	muls.w	d2,d5
	add.l	d5,d4
	add.l	d4,d3
	add.l	d3,d3
	swap	d3
	movem.w	6(a0),d4-d6
	muls.w	d0,d4
	muls.w	d1,d5
	muls.w	d2,d6
	add.l	d6,d5
	add.l	d5,d4
	add.l	d4,d4
	swap	d4
	muls.w	$c(a0),d0
	muls.w	$e(a0),d1
	muls.w	$10(a0),d2
	add.l	d2,d1
	add.l	d1,d0
	add.l	d0,d0
	swap	d0
	asr.w	#1,d0
	asr.w	#1,d3
	asr.w	#1,d4
	add.w	d7,d0
	move.w	d3,(a3)+
	move.w	d4,(a3)+
	move.w	d0,(a3)+
	cmpi.w	#$8000,(a2)
	bne.w	.loop2
; draw the visible faces
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	#$ffff8000,BLTBDAT(a6)
	move.w	#$24,BLTCMOD(a6)
	move.l	VScreenH(pc),a5
	lea	2(a2),a4
	lea	ObjPoints,a0
	clr.b	PlaneMask
	move.l	#FaceVisible,FaceVisPtr

.face:
	movem.w	6(a4),d4-d5
	movem.w	0(a0,d4.w),d0-d1
	movem.w	0(a0,d5.w),d2-d3
	move.w	4(a4),d5
	sub.w	0(a0,d5.w),d0
	sub.w	2(a0,d5.w),d1
	sub.w	0(a0,d5.w),d2
	sub.w	2(a0,d5.w),d3
	muls.w	d0,d3
	muls.w	d1,d2
	sub.l	d2,d3
	bge.w	.hidden
	addq.b	#1,PlaneMask			; colour = count of visible faces (1, 2 or 3)
	move.w	(a4),d5
	subq.w	#2,d5
	lea	2(a4),a1
.loop3
	move.w	(a1)+,d4
	movem.w	0(a0,d4.w),d0-d1
	move.w	(a1),d4
	movem.w	0(a0,d4.w),d2-d3
	bsr.w	RubberLine
	dbf	d5,.loop3
	move.w	(a1),d4
	movem.w	0(a0,d4.w),d0-d1
	move.w	2(a4),d4
	movem.w	0(a0,d4.w),d2-d3
	bsr.w	RubberLine
	move.l	FaceVisPtr(pc),a1
	st	(a1)
	bra.s	.nextface

.hidden:
	move.l	FaceVisPtr(pc),a1
	clr.b	(a1)

.nextface:
	addq.l	#1,FaceVisPtr
	move.w	(a4)+,d0
	add.w	d0,d0
	add.w	d0,a4
	cmpi.w	#$8000,(a4)
	bne.w	.face
; fill
	cmpi.w	#$7fff,BoxXMin
	beq.w	.rotate
	lea	$1290(a5),a5
	lea	-$12(a5),a5
	movem.w	BoxXMin(pc),d0-d3
	move.w	#131,d4
	sub.w	d3,d4
	mulu.w	#36,d4
	sub.w	d4,a5
	move.w	d2,d4
	asr.w	#3,d4
	add.w	d4,a5
	sub.w	d0,d2
	asr.w	#4,d2
	addq.w	#1,d2
	tst.w	d0
	beq.s	.skip6
	addq.w	#1,d2
.skip6
	sub.w	d1,d3
	addq.w	#1,d3
	asl.w	#7,d3
	add.w	d2,d3
	moveq	#18,d4
	add.w	d2,d2
	sub.w	d2,d4
	WAITBLIT14
	move.l	#$9f00012,BLTCON0(a6)		; channels AD, D=A
	move.w	d4,BLTAMOD(a6)
	move.w	d4,BLTDMOD(a6)
	move.l	a5,BLTAPTH(a6)
	move.l	a5,BLTDPTH(a6)
	move.w	d3,BLTSIZE(a6)

.rotate:
	lea	RubberObject(pc),a4
	move.w	6(a4),d0
	move.w	8(a4),d1
	move.w	$a(a4),d2
	neg.w	d1
	add.w	d0,(a4)
	add.w	d1,2(a4)
	add.w	d2,4(a4)
	andi.w	#$7fe,(a4)
	andi.w	#$7fe,2(a4)
	andi.w	#$7fe,4(a4)
; push the new frame into the copper list, moving all the others one band up
	move.l	VScreenH(pc),d0
	addi.w	#$1200,d0
	lea	RubberCopper+6,a0		; first BPL1PTH value
	moveq	#30,d1
	move.w	#144,d2
.loop4
	move.w	$20(a0),(a0)			; from the next band
	move.w	$24(a0),4(a0)
	move.w	$28(a0),8(a0)
	move.w	$2c(a0),$c(a0)
	move.w	$30(a0),$10(a0)
	move.w	$34(a0),$14(a0)
	move.w	$38(a0),$18(a0)
	sub.w	d2,4(a0)			; next line band of the same frame
	sub.w	d2,$c(a0)
	add.w	#32,a0
	dbf	d1,.loop4
	move.w	d0,RubberCopper+970
	addi.w	#18,d0
	move.w	d0,RubberCopper+978
	swap	d0
	move.w	d0,RubberCopper+966
	move.w	d0,RubberCopper+974
	move.w	#-2,RubberCopper+994		; end of the wrapped WAIT
	addq.w	#4,RubberIndex
	cmpi.w	#124,RubberIndex
	blt.s	.skip7
	clr.w	RubberIndex
.skip7
	rts
FaceVisPtr:
	dc.l	$00000000
FaceVisible:
	ds.w	3

*----------------------------------------------------------------------
* Draw a line in plane 1, plane 2 or both, depending on PlaneMask.
*----------------------------------------------------------------------
RubberLine:
	cmp.w	d1,d3
	ble.s	.skip
	exg	d0,d2
	exg	d1,d3
.skip
	cmp.w	d1,d3
	beq.w	.skip8
	move.l	a5,a2
	moveq	#15,d4
	and.w	d2,d4
	sub.w	d3,d1
	mulu.w	#36,d3
	add.w	d3,a2
	sub.w	d2,d0
	blt.s	.skip3
	cmp.w	d0,d1
	bge.s	.skip2
	moveq	#19,d7
	bra.s	.skip5
.skip2
	moveq	#3,d7
	exg	d1,d0
	bra.s	.skip5
.skip3
	neg.w	d0
	cmp.w	d0,d1
	bge.s	.skip4
	moveq	#23,d7
	bra.s	.skip5
.skip4
	moveq	#11,d7
	exg	d1,d0
.skip5
	add.w	d1,d1
	asr.w	#3,d2
	add.w	d2,a2
	move.w	d1,d2
	swap	d4
	asr.l	#4,d4
	ori.w	#$b4a,d4
	swap	d7
	move.w	d4,d7
	swap	d7
	move.w	d0,d6
	asl.w	#6,d6
	addi.w	#66,d6
	lsl.l	#4,d4
	swap	d4
	not.b	d4
	sub.w	d0,d2
	bge.w	.skip6
	ori.b	#$40,d7
.skip6
	WAITBLIT14
	move.w	d1,BLTBMOD(a6)
	sub.w	d2,d0
	neg.w	d0
	move.w	d0,BLTAMOD(a6)
	move.b	PlaneMask(pc),d0
	btst.l	#0,d0
	beq.s	.skip7
	bchg.b	d4,(a2)				; XOR the first pixel
	move.l	d7,BLTCON0(a6)
	move.l	a2,BLTCPTH(a6)
	move.l	a2,BLTDPTH(a6)
	move.w	d2,BLTAPTL(a6)
	move.w	d6,BLTSIZE(a6)
.skip7
	add.w	#18,a2
	btst.l	#1,d0
	beq.s	.skip8
	bchg.b	d4,(a2)
	WAITBLIT14
	move.l	d7,BLTCON0(a6)
	move.l	a2,BLTCPTH(a6)
	move.l	a2,BLTDPTH(a6)
	move.w	d2,BLTAPTL(a6)
	move.w	d6,BLTSIZE(a6)
.skip8
	rts

*----------------------------------------------------------------------
* Matrix of the three rotations, from the angles d0,d1,d2
*----------------------------------------------------------------------
MakeMatrix:
	lea	SineTable,a3
	lea	$200(a3),a4
	lea	MatrixSinCos(pc),a0		; cosine, sine of each angle
	move.w	0(a4,d0.w),(a0)
	move.w	0(a3,d0.w),2(a0)
	move.w	0(a4,d1.w),4(a0)
	move.w	0(a3,d1.w),6(a0)
	move.w	0(a4,d2.w),8(a0)
	move.w	0(a3,d2.w),$a(a0)
	lea	Matrix(pc),a1
	move.w	2(a0),$e(a1)
	neg.w	2(a0)
	move.w	4(a0),(a1)
	clr.w	2(a1)
	move.w	(a0),8(a1)
	move.w	6(a0),d0
	muls.w	2(a0),d0
	add.l	d0,d0
	swap	d0
	move.w	d0,6(a1)
	move.w	6(a0),d0
	muls.w	(a0),d0
	add.l	d0,d0
	swap	d0
	move.w	d0,$c(a1)
	move.w	6(a0),d0
	neg.w	d0
	move.w	d0,4(a1)
	move.w	4(a0),d0
	muls.w	2(a0),d0
	add.l	d0,d0
	swap	d0
	move.w	d0,$a(a1)
	move.w	4(a0),d0
	muls.w	(a0),d0
	add.l	d0,d0
	swap	d0
	move.w	d0,$10(a1)
	move.w	8(a0),d0
	muls.w	4(a0),d0
	add.l	d0,d0
	swap	d0
	move.w	d0,(a1)
	move.w	$a(a0),d0
	muls.w	4(a0),d0
	add.l	d0,d0
	swap	d0
	neg.w	d0
	move.w	d0,2(a1)
	move.w	8(a0),d0
	muls.w	6(a1),d0
	add.l	d0,d0
	swap	d0
	move.w	$a(a0),d1
	muls.w	(a0),d1
	add.l	d1,d1
	swap	d1
	add.w	d1,d0
	move.w	8(a0),d2
	muls.w	(a0),d2
	add.l	d2,d2
	swap	d2
	move.w	$a(a0),d3
	muls.w	6(a1),d3
	add.l	d3,d3
	swap	d3
	sub.w	d3,d2
	move.w	d0,6(a1)
	move.w	d2,8(a1)
	move.w	8(a0),d0
	muls.w	$c(a1),d0
	add.l	d0,d0
	swap	d0
	move.w	$a(a0),d1
	muls.w	$e(a1),d1
	add.l	d1,d1
	swap	d1
	add.w	d1,d0
	move.w	8(a0),d2
	muls.w	$e(a1),d2
	add.l	d2,d2
	swap	d2
	move.w	$a(a0),d3
	muls.w	$c(a1),d3
	add.l	d3,d3
	swap	d3
	sub.w	d3,d2
	move.w	d0,$c(a1)
	move.w	d2,$e(a1)
	rts
MatrixSinCos:
	ds.w	6
Matrix:						; 3 x 3, fractions of 32768
	ds.w	9

*----------------------------------------------------------------------
* Light: colour of a face = cosine of the angle between its normal and the
* vector to the lamp.  Each face has a ramp of 34 colours.
*----------------------------------------------------------------------
LightFaces:
	lea	RubberCopper+982,a1		; colours of the last band
	lea	FaceVisible(pc),a2
	lea	ObjNormals,a3
	lea	FaceRampMid(pc),a4
	moveq	#5,d7
	clr.b	StarDots

.face:
* vector from the face to the light
	movem.w	LightPos(pc),d0-d2
	sub.w	0(a3),d0
	sub.w	2(a3),d1
	sub.w	4(a3),d2
	bsr.w	Normalise			; make it 4096 units long
	movem.w	(a3)+,d3-d5
	tst.b	(a2)+
	beq.s	.next
	sub.w	LightOriginX(pc),d3
	sub.w	LightOriginY(pc),d4
	sub.w	RubberZ(pc),d5
; scalar product
	muls.w	d3,d0
	muls.w	d4,d1
	muls.w	d5,d2
	add.l	d2,d1
	add.l	d1,d0
	swap	d0
	add.w	d0,d0
	move.w	0(a4,d0.w),(a1)
	addq.w	#4,a1
	addq.b	#1,StarDots
	cmpi.b	#3,StarDots
	beq.s	.skip

.next:
	add.w	#68,a4
	dbf	d7,.face
.skip
	rts
FaceRamps:					; index -17..16 around the centre of each ramp
	dc.w	$0111,$0111,$0222,$0222,$0222,$0333,$0333,$0333,$0444,$0444,$0555,$0555,$0666,$0666,$0777,$0777,$0888
FaceRampMid:
	dc.w	$0888,$0999,$0999,$0bbb,$0ccc,$0ccc,$0ddd,$0ddd,$0eee,$0eee,$0fff,$0fff,$0fff,$0fff,$0fff,$0fff,$0fff
	dc.w	$0001,$0001,$0001,$0001,$0001,$0002,$0002,$0002,$0024,$0024,$0035,$0035,$0036,$0036,$0047,$0047,$0048
	dc.w	$0048,$0059,$0059,$005a,$005a,$006b,$006b,$006c,$006c,$007d,$007d,$007e,$007e,$008f,$008f,$008f,$008f
	dc.w	$0100,$0100,$0201,$0201,$0201,$0302,$0302,$0302,$0402,$0402,$0503,$0503,$0603,$0603,$0704,$0704,$0804
	dc.w	$0804,$0905,$0905,$0a05,$0a05,$0b06,$0b06,$0c06,$0c06,$0d07,$0d07,$0e07,$0e07,$0f08,$0f08,$0f08,$0f08
	dc.w	$0010,$0010,$0021,$0021,$0021,$0032,$0032,$0032,$0042,$0042,$0053,$0053,$0063,$0063,$0074,$0074,$0084
	dc.w	$0084,$0095,$0095,$00a5,$00a5,$00b6,$00b6,$00c6,$00c6,$00d7,$00d7,$00e7,$00e7,$00f8,$00f8,$00f9,$00f9
	dc.w	$0100,$0100,$0200,$0200,$0200,$0300,$0300,$0300,$0400,$0400,$0500,$0500,$0600,$0600,$0700,$0700,$0800
	dc.w	$0800,$0900,$0900,$0a00,$0a00,$0b00,$0b00,$0c00,$0c00,$0d00,$0d00,$0e00,$0e00,$0f00,$0f00,$0f00,$0f00
	dc.w	$0100,$0100,$0210,$0210,$0210,$0320,$0320,$0320,$0420,$0420,$0530,$0530,$0630,$0630,$0740,$0740,$0840
	dc.w	$0840,$0950,$0950,$0a50,$0a50,$0b60,$0b60,$0c60,$0c60,$0d70,$0d70,$0e70,$0e70,$0f80,$0f80,$0f90,$0f90

*----------------------------------------------------------------------
* Scale the vector d0,d1,d2 to the length 4096.  The square root is found with
* a first guess from the highest bit and two Newton iterations.
*----------------------------------------------------------------------
Normalise:
	move.w	d0,d3
	move.w	d1,d4
	move.w	d2,d5
	muls.w	d0,d3
	muls.w	d1,d4
	muls.w	d2,d5
	add.l	d5,d4
	add.l	d4,d3
	beq.s	.skip
	move.l	d3,d6
	moveq	#31,d4
.loop
	btst.l	d4,d3				; find the highest bit
	dbne	d4,.loop
	lsr.w	#1,d4
	moveq	#0,d5
	bset.l	d4,d5
	divu.w	d5,d3				; first iteration
	add.w	d3,d5
	lsr.w	#1,d5
	beq.s	.skip
	divu.w	d5,d6				; second iteration
	add.w	d6,d5
	lsr.w	#1,d5
	beq.s	.skip
	moveq	#12,d6
	ext.l	d0
	lsl.l	d6,d0
	divs.w	d5,d0
	ext.l	d1
	lsl.l	d6,d1
	divs.w	d5,d1
	ext.l	d2
	lsl.l	d6,d2
	divs.w	d5,d2
.skip
	rts
LightOriginX:
	dc.w	$0000
LightOriginY:
	dc.w	$0000
LightPos:
	dc.w	0,0,1
RubberCentre:
	dc.w	$0048,$0045
RubberZ:
	dc.w	$01cc

*----------------------------------------------------------------------
* Angles, rotation speeds
*----------------------------------------------------------------------
RubberObject:
	dc.w	0,0,0
	dc.w	4,10,6

*----------------------------------------------------------------------
* Corners
*----------------------------------------------------------------------
	dc.w	-500,-500,-500
	dc.w	500,-500,-500
	dc.w	500,500,-500
	dc.w	-500,500,-500
	dc.w	-500,-500,500
	dc.w	500,-500,500
	dc.w	500,500,500
	dc.w	-500,500,500
	dc.w	$8100

*----------------------------------------------------------------------
* Centres of the faces = their normals
*----------------------------------------------------------------------
	dc.w	0,0,-500
	dc.w	0,0,500
	dc.w	0,-500,0
	dc.w	0,500,0
	dc.w	500,0,0
	dc.w	-500,0,0
	dc.w	$8000

*----------------------------------------------------------------------
* Faces: number of corners, corner numbers
*----------------------------------------------------------------------
	dc.w	4,3,2,1,0
	dc.w	4,4,5,6,7
	dc.w	4,0,1,5,4
	dc.w	4,2,3,7,6
	dc.w	4,1,2,6,5
	dc.w	4,4,7,3,0
	dc.w	$8000				; end of list
