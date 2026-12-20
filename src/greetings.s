*----------------------------------------------------------------------
* src/greetings.s - "star wars" greetings list
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* One bitplane text that scrolls up.  Perspective is made in the picture
* itself: every third line gets one pixel narrower per frame as it moves up,
* and the copper spreads the lines vertically.
*----------------------------------------------------------------------
ShowGreetings:
	move.l	#ChipScreen,a0
	move.l	#GreetScreenEnd,a1
.loop
	clr.l	(a0)+
	cmp.l	a1,a0
	bcs.s	.loop
	bsr.w	BuildGreetCopper
	bsr.w	ConvertText
	move.w	#$8400,DMACON(a6)		; enable BLITTER-NASTY
	move.l	#CopGreetings,d0
	bsr.w	SetPartCopper
.loop2
	bsr.w	WaitVblank
	bsr.w	WaitVblank			; 25 frames per second
	bsr.w	ScrollGreetings
	bsr.w	PrintGreetLine
	bsr.w	SqueezeLines
	tst.b	GreetDone
	beq.s	.loop2
	move.w	#$400,DMACON(a6)		; disable BLITTER-NASTY
	rts

ConvertText:
	lea	GreetText(pc),a0
	lea	GreetOffsets,a1
	lea	GreetGlyphs-$40(pc),a2
	move.l	a1,GreetPtr
.loop
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.s	.skip
	add.w	d0,d0
	move.w	0(a2,d0.w),(a1)+
	bra.s	.loop
.skip
	move.w	#-1,(a1)+
	rts
GreetPtr:
	dc.l	0
GreetDelay:
	dc.w	$0001
GreetDone:
	dc.w	$0000

*----------------------------------------------------------------------
* Print a new line of 20 characters every 15 steps.
*----------------------------------------------------------------------
PrintGreetLine:
	subq.w	#1,GreetDelay
	beq.w	.print
	rts

.print:
	move.w	#15,GreetDelay
	moveq	#19,d7
	move.l	#GreetNewLine,d1
.loop
	moveq	#0,d0
	move.l	GreetPtr,a0
	move.w	(a0)+,d0
	bpl.s	.skip
	st	GreetDone
	rts
.skip
	move.l	a0,GreetPtr
	addi.l	#GreetFont,d0
	bsr.w	WaitBlitter
	move.w	#$9f0,BLTCON0(a6)		; channels AD, D=A
	clr.w	BLTCON1(a6)
	move.w	#$ffff,BLTAFWM(a6)
	move.l	d0,BLTAPTH(a6)
	move.l	d1,BLTDPTH(a6)
	move.l	#$260026,BLTAMOD(a6)
	move.w	#$301,BLTSIZE(a6)		; 12 lines x 1 words
	addq.w	#2,d1
	dbf	d7,.loop
	rts

WaitBlitter:
	WAITBLIT
	rts

ScrollGreetings:
* move everything one line up
	bsr.w	WaitBlitter
	move.w	#$9f0,BLTCON0(a6)		; channels AD, D=A
	move.w	#0,BLTCON1(a6)
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	#GreetLine2,BLTAPTH(a6)
	move.l	#ChipScreen,BLTDPTH(a6)
	clr.l	BLTAMOD(a6)
	move.w	#$3514,BLTSIZE(a6)		; 212 lines x 20 words
	rts

*----------------------------------------------------------------------
* Squeeze every third line horizontally by a pixel (left half to the right,
* right half to the left).  The masks protect the words that overlap.
*----------------------------------------------------------------------
SqueezeLines:
	WAITBLIT
	move.w	#$19f0,BLTCON0(a6)		; A->D, shift 1
	move.l	#$ffffffff,BLTAFWM(a6)
	lea	SqueezeBlits(pc),a0
	moveq	#0,d5
	lea	GreetLastLine,a1
	lea	SqueezeMasks(pc),a2
	move.w	#199,d0
	moveq	#2,d6
.loop
	subq.w	#1,d6
	bne.s	.skip
	moveq	#2,d6
	bsr.w	SqueezeOne
.skip
	sub.w	#40,a1
	dbf	d0,.loop
	rts

SqueezeOne:
	move.l	0(a0,d5.w),d4
	bsr.w	WaitBlitter
	moveq	#0,d2
	cmpi.b	#36,d5
	bne.s	.skip
	move.w	(a2)+,d3
	move.w	$12(a1),d2
	and.w	d3,d2
	not.w	d3
	and.w	d3,$12(a1)
; left part: shift right
.skip
	clr.w	BLTCON1(a6)
	move.l	a1,BLTAPTH(a6)
	move.l	a1,BLTDPTH(a6)
	move.w	d4,BLTAMOD(a6)
	move.w	d4,BLTDMOD(a6)
	swap	d4
	move.w	d4,BLTSIZE(a6)
	bsr.w	WaitBlitter
	or.w	d2,$12(a1)
	add.w	#38,a1
	cmpi.b	#36,d5
	bne.s	.skip2
	move.w	$28(a2),d3
	move.w	-$12(a1),d2
	and.w	d3,d2
	not.w	d3
	and.w	d3,-$12(a1)
	moveq	#-4,d5
; right part: descending blit = shift left
.skip2
	move.w	#2,BLTCON1(a6)
	move.w	a1,BLTAPTL(a6)
	move.w	a1,BLTDPTL(a6)
	move.w	d4,BLTSIZE(a6)
	sub.w	#38,a1
	bsr.w	WaitBlitter
	or.w	d2,$14(a1)
	addq.w	#4,d5
	rts
SqueezeBlits:					; BLTSIZE, modulo
	dc.w	$0045,$001e
	dc.w	$0043,$0022
	dc.w	$0049,$0016
	dc.w	$0042,$0024
	dc.w	$0047,$001a
	dc.w	$0041,$0026
	dc.w	$0046,$001c
	dc.w	$0048,$0018
	dc.w	$0044,$0020
	dc.w	$004a,$0014
SqueezeMasks:
	dc.w	$00ff,$000f,$0fff,$007f,$0007,$07ff,$003f,$0007,$03ff,$001f
	dc.w	$0003,$01ff,$000f,$0001,$00ff,$0007,$0001,$007f,$0003,$0001
	dc.w	$003f,$ff00,$f000,$fff0,$ff80,$f800,$fff8,$ffc0,$fc00,$fffc
	dc.w	$fff0,$fe00,$fffe,$fff0,$ff00,$fffe,$fff8,$ff80,$fffe,$fffc
	dc.w	$ffc0,$ffff

*----------------------------------------------------------------------
* Build the copper list: for each line a bitplane pointer into the text
* (sine, so that lines get denser towards the top) and a darker green.
*----------------------------------------------------------------------
BuildGreetCopper:
	lea	GreetCopper,a0
	move.w	#$7d09,d7
	move.w	#131,d6
	move.w	#532,d5
	move.w	#$6d60,d2
	move.w	#8520,d1
	lea	GreetSine(pc),a1
.loop
	move.w	0(a1,d5.w),d0			; y = sin(i) * 180 / 28000
	muls.w	#180,d0
	divs.w	d2,d0
	move.w	d0,d4
	beq.s	.skip
	asr.w	#4,d4
	addq.w	#3,d4
.skip
	andi.w	#$f,d4
	move.w	d4,d3
	lsl.w	#4,d3
	move.w	d3,d4
	move.w	#COLOR03,(a0)+
	move.w	d4,(a0)+
	move.w	#COLOR01,(a0)+
	move.w	d4,(a0)+
; shadow = the text once more, one line before and darker
	subi.w	#64,d4
	bpl.s	.skip2
	moveq	#0,d4
.skip2
	move.w	#COLOR02,(a0)+
	move.w	d4,(a0)+
	mulu.w	#40,d0
	move.w	#BPL1PTL,(a0)+
	move.w	d0,(a0)+
	move.w	#BPL2PTL,(a0)+			; previous line
	move.w	d1,(a0)+
	move.w	d0,d1
	tst.w	d6
	beq.s	.skip3
	move.w	d7,(a0)+
	move.w	#-2,(a0)+
	addi.w	#$100,d7
	subq.w	#2,d5
	dbf	d6,.loop
; end: jump to CopLower
.skip3
	move.l	#$ffe1fffe,(a0)+		; wait line 255
	move.w	#COP2LCH,(a0)+
	move.w	#(CopLower-Image+ORIGIN)>>16,(a0)+
	move.w	#COP2LCL,(a0)+
	move.w	#(CopLower-Image+ORIGIN)&$ffff,(a0)+
	move.l	#COPJMP2<<16,(a0)+
	rts

	include	"copper/greetings.s"
