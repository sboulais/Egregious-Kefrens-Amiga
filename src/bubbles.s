*----------------------------------------------------------------------
* src/bubbles.s - rising bubbles made of reused sprites
* 77 bubbles with only four of the eight hardware sprites: each sprite DMA
* list holds many small images one below the other.  Moving a bubble means
* decrementing VSTART and VSTOP in its control words.  When the first image
* of a list leaves the top, everything is shifted by one slot: the gap between
* images is constant, so only the x positions have to be copied downwards.
*----------------------------------------------------------------------

MoveBubbles:
* layer 1: 9 large bubbles, 16 lines, 6 pixels per frame
	lea	BubbleSprites,a0
	moveq	#0,d1
	subq.b	#6,(a0)				; VSTART
	subq.b	#6,2(a0)			; VSTOP
	cmpi.b	#107,(a0)			; the top one has left?
	bhi.s	.skip
	moveq	#17,d1				; yes: move all down by one slot (17 lines)
	move.b	$45(a0),1(a0)			; and take over the x position of the next
.skip
	add.b	d1,(a0)
	add.b	d1,2(a0)
	lea	$44(a0),a0
	moveq	#6,d0
.loop
	subq.b	#6,(a0)
	subq.b	#6,2(a0)
	add.b	d1,(a0)
	add.b	d1,2(a0)
	tst.b	d1
	beq.s	.skip2
	move.b	$45(a0),1(a0)
.skip2
	lea	$44(a0),a0
	dbf	d0,.loop
	subq.b	#6,(a0)
	subq.b	#6,2(a0)
	add.b	d1,(a0)
	add.b	d1,2(a0)
	tst.b	d1
	beq.s	.skip3
	bsr.w	Random				; new random x for the last one
	add.b	d0,1(a0)
.skip3
	lea	$44(a0),a0
; layer 2: 12 bubbles, 11 lines, 4 pixels per frame
	moveq	#0,d1
	subq.b	#4,(a0)
	subq.b	#4,2(a0)
	cmpi.b	#112,(a0)
	bhi.s	.skip4
	moveq	#12,d1
	move.b	1(a0),d2
	move.b	$31(a0),1(a0)
.skip4
	add.b	d1,(a0)
	add.b	d1,2(a0)
	lea	$30(a0),a0
	moveq	#9,d0
.loop2
	subq.b	#4,(a0)
	subq.b	#4,2(a0)
	tst.b	d1
	beq.s	.skip5
	add.b	d1,(a0)
	add.b	d1,2(a0)
	move.b	$31(a0),1(a0)
.skip5
	lea	$30(a0),a0
	dbf	d0,.loop2
	subq.b	#4,(a0)
	subq.b	#4,2(a0)
	tst.b	d1
	beq.s	.skip6
	add.b	d1,(a0)
	add.b	d1,2(a0)
	bsr.w	Random
	add.b	d0,1(a0)
.skip6
	lea	$30(a0),a0
; layer 3: 23 bubbles, 5 lines, 2 pixels per frame
	moveq	#0,d1
	subq.b	#2,(a0)
	subq.b	#2,2(a0)
	cmpi.b	#118,(a0)
	bhi.s	.skip7
	moveq	#6,d1
	move.b	1(a0),d2
	move.b	$19(a0),1(a0)
.skip7
	add.b	d1,(a0)
	add.b	d1,2(a0)
	lea	$18(a0),a0
	moveq	#20,d0
.loop3
	subq.b	#2,(a0)
	subq.b	#2,2(a0)
	tst.b	d1
	beq.s	.skip8
	add.b	d1,(a0)
	add.b	d1,2(a0)
	move.b	$19(a0),1(a0)
.skip8
	lea	$18(a0),a0
	dbf	d0,.loop3
	subq.b	#2,(a0)
	subq.b	#2,2(a0)
	tst.b	d1
	beq.s	.skip9
	add.b	d1,(a0)
	add.b	d1,2(a0)
	bsr.w	Random
	add.b	d0,1(a0)
.skip9
	lea	$18(a0),a0
; layer 4: 33 bubbles, 3 lines, 1 pixel per frame
	moveq	#0,d1
	subq.b	#1,(a0)
	subq.b	#1,2(a0)
	cmpi.b	#120,(a0)
	bhi.s	.skip10
	moveq	#4,d1
	move.b	$11(a0),1(a0)
.skip10
	add.b	d1,(a0)
	add.b	d1,2(a0)
	lea	$10(a0),a0
	moveq	#30,d0
.loop4
	subq.b	#1,(a0)
	subq.b	#1,2(a0)
	tst.b	d1
	beq.s	.skip11
	add.b	d1,(a0)
	add.b	d1,2(a0)
	move.b	$11(a0),1(a0)
.skip11
	lea	$10(a0),a0
	dbf	d0,.loop4
	subq.b	#1,(a0)
	subq.b	#1,2(a0)
	tst.b	d1
	beq.s	.skip12
	add.b	d1,(a0)
	add.b	d1,2(a0)
	bsr.w	Random
	add.b	d0,1(a0)
.skip12
	rts

*----------------------------------------------------------------------
* Pseudo random number generator: multiplies a seed by the raster position,
* then scrambles it.
*----------------------------------------------------------------------
Random:
	move.w	VHPOSR(a6),d0			; raster position
	muls.w	RandomSeed(pc),d0
	or.w	d0,RandomSeed
	eori.w	#$1841,d0
	and.w	d0,RandomSeed
	addi.w	#4673,RandomSeed
	rts
RandomSeed:
	dc.w	$8ec1
BubbleLayer1:					; sprite list of each layer
	dc.l	0
BubbleLayer2:
	dc.l	0
BubbleLayer3:
	dc.l	0
BubbleLayer4:
	dc.l	0

*----------------------------------------------------------------------
* Build the four sprite lists and store their addresses in CopMain.
*----------------------------------------------------------------------
InitBubbles:
	lea	BubbleImages,a2
	lea	BubbleSprites,a0
	move.l	a0,BubbleLayer1
	move.l	#$80009000,d0			; VSTART $80, VSTOP $90: 16 lines
	moveq	#8,d3				; 9 images
	bsr.w	BuildLayer1
	move.l	a0,BubbleLayer2
	lea	$40(a2),a2
	move.l	#$80008b00,d0			; 11 lines
	moveq	#11,d3
	bsr.w	BuildLayer2
	move.l	a0,BubbleLayer3
	lea	$2c(a2),a2
	move.l	#$80008500,d0			; 5 lines
	moveq	#22,d3
	bsr.w	BuildLayer3
	move.l	a0,BubbleLayer4
	lea	$14(a2),a2
	move.l	#$80008300,d0			; 3 lines
	moveq	#32,d3
; tiny bubbles: 33 images of 3 lines
.loop
	move.w	CUSTOM+VHPOSR,d1
	or.b	CUSTOM+VHPOSR+1,d1
	swap	d0
	add.b	d1,d0				; random HSTART
	swap	d0
	move.l	d0,(a0)+
	move.l	(a2),(a0)+
	move.l	4(a2),(a0)+
	move.l	8(a2),(a0)+
	addi.l	#$4000400,d0
	dbf	d3,.loop
; SPR0PT, SPR2PT, SPR4PT and SPR6PT
	lea	BubbleLayer1(pc),a0
	lea	BubbleSprPtrs,a1
	moveq	#3,d1
.loop2
	move.l	(a0)+,d0
	move.w	d0,4(a1)
	swap	d0
	move.w	d0,(a1)
	lea	$10(a1),a1
	dbf	d1,.loop2
	rts

BuildLayer1:
	move.w	CUSTOM+VHPOSR,d1
	or.b	CUSTOM+VHPOSR+1,d1
	swap	d0
	add.b	d1,d0
	swap	d0
	move.l	d0,(a0)+
	move.l	a2,a1
	moveq	#15,d2
.loop
	move.l	(a1)+,(a0)+
	dbf	d2,.loop
	addi.l	#$11001100,d0			; next slot 17 lines below
	dbf	d3,BuildLayer1
	rts

BuildLayer2:
	move.w	CUSTOM+VHPOSR,d1
	or.b	CUSTOM+VHPOSR+1,d1
	swap	d0
	add.b	d1,d0
	swap	d0
	move.l	d0,(a0)+
	move.l	a2,a1
	moveq	#10,d2
.loop
	move.l	(a1)+,(a0)+
	dbf	d2,.loop
	addi.l	#$c000c00,d0
	dbf	d3,BuildLayer2
	rts

BuildLayer3:
	move.w	CUSTOM+VHPOSR,d1
	or.b	CUSTOM+VHPOSR+1,d1
	swap	d0
	add.b	d1,d0
	swap	d0
	move.l	d0,(a0)+
	move.l	(a2),(a0)+
	move.l	4(a2),(a0)+
	move.l	8(a2),(a0)+
	move.l	$c(a2),(a0)+
	move.l	$10(a2),(a0)+
	addi.l	#$6000600,d0
	dbf	d3,BuildLayer3
	rts
BubbleImages:					; sprite data: 16, 11, 5 and 3 lines
	incbin	"data/gfx/bubbles.raw"		; 140 bytes

	include	"copper/textpage.s"
