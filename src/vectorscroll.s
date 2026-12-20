*----------------------------------------------------------------------
* src/vectorscroll.s - perspective vector scroller
* A scroller made of filled vector letters lying on a plane.  The same screen
* is shown in four bitplanes, each one 3 lines lower: instant depth.
*----------------------------------------------------------------------

ShowVectorScroll:
	move.l	#VScrollScreenB,VScreenH
	clr.w	VScrollBplL1
	move.w	VScrollBplL1(pc),d0
	addi.w	#132,d0
	move.w	d0,VScrollBplL2
	addi.w	#132,d0
	move.w	d0,VScrollBplL3
	addi.w	#132,d0
	move.w	d0,VScrollBplL4
	move.w	#-192,VScrollX
	clr.w	VLetterCount
	bsr.w	WaitVblank
	move.l	#CopVectorScroll,d0
	bsr.w	SetPartCopper
	move.w	#$8400,DMACON(a6)		; enable BLITTER-NASTY
	lea	EdgeFlags,a0
	move.l	a0,a1
	add.l	#7154,a1
.loop2
	clr.l	(a0)+
	cmp.l	a1,a0
	bcs.s	.loop2

.loop:
	clr.b	VScrollDone
.loop3
	bsr.w	WaitVblank
	bsr.w	DrawVectorScroll
	tst.b	VScrollDone
	beq.s	.loop3
	move.w	#$400,DMACON(a6)		; disable BLITTER-NASTY
	rts
VScreenH:
	dc.w	$0007
VScreenL:
	dc.w	$0c60
VCamera:					; distance, height
	dc.w	500,200

DrawVectorScroll:
* swap the buffers
	eori.w	#$c60,VScreenL
	eori.w	#$c60,VScrollBplL1
	move.w	VScrollBplL1(pc),d0
	addi.w	#132,d0
	move.w	d0,VScrollBplL2
	addi.w	#132,d0
	move.w	d0,VScrollBplL3
	addi.w	#132,d0
	move.w	d0,VScrollBplL4
; clear
	WAITBLIT
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	clr.w	BLTDMOD(a6)
	move.l	VScreenH(pc),d0
	addi.w	#528,d0
	move.l	d0,BLTDPTH(a6)
	move.w	#$f16,BLTSIZE(a6)		; 60 lines x 22 words
	move.l	#$ffffffff,BLTAFWM(a6)
	move.w	#$2c,BLTCMOD(a6)
	move.l	#$ffff8000,BLTBDAT(a6)
	lea	VisibleLetters,a4		; points of the five visible letters
	move.w	VScrollX(pc),a3
	lea	VCamera(pc),a5
	lea	EdgeFlags,a1
	move.l	VScreenH(pc),a0
	add.w	#528,a0
	move.w	#5,VLetterCount			; letters

.letter:
* empty letter?
	movem.w	(a4)+,d0/d2
	tst.w	d0
	bne.s	.skip
	tst.w	d1				; (tests d1 instead of d2)
	bne.s	.skip
	add.w	#44,a4
	bra.w	.nextletter
.skip
	move.w	2(a5),d1
	add.w	a3,d0				; world x = letter x + scroll position
	muls.w	#350,d0
	muls.w	#350,d1
	add.w	0(a5),d2
	divs.w	d2,d0				; perspective
	divs.w	d2,d1
	addi.w	#168,d0
	subi.w	#116,d1
	movem.w	d0-d1,VFirstPoint
	movem.w	d0-d1,VLastPoint
	moveq	#10,d7

.point:
	movem.w	(a4)+,d0/d2
	move.w	2(a5),d1
	add.w	a3,d0
	muls.w	#350,d0
	muls.w	#350,d1
	add.w	0(a5),d2
	divs.w	d2,d0
	divs.w	d2,d1
	addi.w	#168,d0
	subi.w	#116,d1
	movem.w	VLastPoint(pc),d2-d3
	movem.w	d0-d1,VLastPoint
	bsr.w	VScrollLine
	dbf	d7,.point
; close the polygon
	movem.w	VFirstPoint(pc),d0-d1
	movem.w	VLastPoint(pc),d2-d3
	bsr.w	VScrollLine

.nextletter:
	add.w	#140,a3				; letters are 140 units wide
	subq.w	#1,VLetterCount
	bne.w	.letter
	subq.w	#5,VScrollX			; scroll
	cmpi.w	#-332,VScrollX
	bge.w	.skip4
; a letter has left: shift the list and fetch the next character
	addi.w	#140,VScrollX
	move.l	#VisibleLetters,d0
	move.l	d0,d1
	addi.l	#48,d0
	WAITBLIT
	move.l	d0,BLTAPTH(a6)
	move.l	d1,BLTDPTH(a6)
	move.l	#$9f00000,BLTCON0(a6)		; channels AD, D=A
	clr.l	BLTAMOD(a6)
	move.w	#$118,BLTSIZE(a6)		; 4 lines x 24 words

.fetch:
	move.l	VScrollPtr(pc),a0
	moveq	#0,d0
	move.b	(a0)+,d0
	bpl.s	.skip2				; $ff = end
	move.l	a0,VScrollPtr
	st	VScrollDone
	bra.s	.skip4
.skip2
	move.l	a0,VScrollPtr
	subi.b	#64,d0
	bpl.s	.skip3
	moveq	#0,d0
.skip3
	mulu.w	#48,d0
	lea	VectorFont(pc),a0
	add.l	d0,a0
	lea	LastLetter,a1
	moveq	#11,d0
	WAITBLIT14				; 14 & 7 = 6: blitter busy again
.loop
	move.l	(a0)+,(a1)+
	dbf	d0,.loop
; fill the right border where lines were clipped
.skip4
	move.l	VScreenH(pc),a0
	lea	EdgeFlags,a1
	lea	$23b(a0),a0
	moveq	#0,d0
	moveq	#44,d1
	moveq	#1,d2
	moveq	#59,d7
.loop2
	eor.b	d0,(a0)
	tst.b	(a1)+
	beq.s	.skip5
	not.b	-1(a1)
	eor.b	d2,d0
.skip5
	add.w	d1,a0
	dbf	d7,.loop2
	sub.w	#44,a0
; area fill, 59 lines
	WAITBLIT
	move.l	a0,BLTAPTH(a6)
	move.l	a0,BLTDPTH(a6)
	move.l	#$9f00012,BLTCON0(a6)		; channels AD, D=A
	clr.l	BLTAMOD(a6)
	move.w	#$ed6,BLTSIZE(a6)		; 59 lines x 22 words
	rts
VScrollDone:
	dc.w	$0000
VLetterCount:
	dc.w	$0000
VScrollPtr:
	dc.l	VScrollText
VScrollText:
	dc.b	"EGREGIOUS      ",$ff
	dc.b	"LETS HAVE SOME MORE PLASMA      ",$ff,$00

*----------------------------------------------------------------------
* Clip horizontally and draw a line.
*----------------------------------------------------------------------
VScrollLine:
	cmp.w	d1,d3
	ble.s	.skip
	exg	d0,d2
	exg	d1,d3
.skip
	cmpi.w	#351,d0
	ble.w	.skip2
	cmpi.w	#351,d2
	bgt.w	.done
.skip2
	tst.w	d0
	bge.w	.skip5
	tst.w	d2
	blt.w	.done
	cmp.w	d1,d3
	bne.s	.skip3
	move.w	d3,d4
	bra.s	.skip4
.skip3
	moveq	#0,d4
	bsr.w	ClipX
.skip4
	moveq	#0,d0
	move.w	d4,d1
.skip5
	tst.w	d2
	bge.w	.skip8
	cmp.w	d1,d3
	bne.s	.skip6
	move.w	d1,d4
	bra.s	.skip7
.skip6
	moveq	#0,d4
	bsr.w	ClipX
.skip7
	moveq	#0,d2
	move.w	d4,d3
.skip8
	cmpi.w	#351,d0
	ble.w	.skip12
	cmp.w	d1,d3
	bne.s	.skip9
	move.w	d3,d4
	bra.s	.skip10
.skip9
	move.w	#351,d4
	bsr.w	ClipX
.skip10
	move.w	#351,d0
	move.w	d4,d1
	cmpi.w	#59,d4
	bgt.s	.skip12
	tst.w	d4
	bge.w	.skip11
	moveq	#0,d4
.skip11
	not.b	0(a1,d4.w)
.skip12
	cmpi.w	#351,d2
	ble.w	.skip16
	cmp.w	d1,d3
	bne.s	.skip13
	move.w	d1,d4
	bra.s	.skip14
.skip13
	move.w	#351,d4
	bsr.w	ClipX
.skip14
	move.w	#351,d2
	move.w	d4,d3
	cmpi.w	#59,d4
	bgt.s	.skip16
	tst.w	d4
	bge.s	.skip15
	moveq	#0,d4
.skip15
	not.b	0(a1,d4.w)
.skip16
	move.l	a0,a2
	moveq	#15,d4
	and.w	d2,d4
	sub.w	d3,d1
	mulu.w	#44,d3
	add.w	d3,a2
	sub.w	d2,d0
	blt.s	.skip18
	cmp.w	d0,d1
	bge.s	.skip17
	moveq	#19,d5
	bra.s	.skip20
.skip17
	moveq	#3,d5
	exg	d1,d0
	bra.s	.skip20
.skip18
	neg.w	d0
	cmp.w	d0,d1
	bge.s	.skip19
	moveq	#23,d5
	bra.s	.skip20
.skip19
	moveq	#11,d5
	exg	d1,d0
.skip20
	add.w	d1,d1
	asr.w	#3,d2
	add.w	d2,a2
	move.w	d1,d2
	swap	d4
	asr.l	#4,d4
	ori.w	#$b4a,d4
	swap	d5
	move.w	d4,d5
	swap	d5
	move.w	d0,d6
	addq.w	#1,d6
	asl.w	#6,d6
	addq.b	#2,d6
	lsl.l	#4,d4
	swap	d4
	not.b	d4
	sub.w	d0,d2
	bge.s	.skip21
	ori.w	#$40,d5
.skip21
	WAITBLIT14
	move.w	d1,BLTBMOD(a6)
	move.w	d2,d1
	sub.w	d0,d1
	move.w	d1,BLTAMOD(a6)
	bchg.b	d4,(a2)				; XOR the first pixel: avoids fill errors at corners
	move.l	d5,BLTCON0(a6)
	move.l	a2,BLTCPTH(a6)
	move.l	a2,BLTDPTH(a6)
	move.w	d2,BLTAPTL(a6)
	move.w	d6,BLTSIZE(a6)

.done:
	rts
VScrollX:
	dc.w	$0000
VFirstPoint:
	dc.l	0
VLastPoint:
	dc.l	0
