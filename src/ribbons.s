*----------------------------------------------------------------------
* src/ribbons.s - filled sine ribbons
* Eight sine curves, one dot per line each, are XORed into a bitplane; the
* blitter fills between them.  The inclusive fill also copies the outlines.
*----------------------------------------------------------------------

ShowRibbons:
	move.l	#CopBlank,d0
	bsr.w	SetPartCopper
	bsr.w	WaitVblank
	bsr.w	InitRibbons
	move.l	#CopRibbons,d0
	bsr.w	SetPartCopper
	move.w	#$8400,DMACON(a6)		; enable BLITTER-NASTY
	move.w	#100,Timer
.loop
	bsr.w	WaitVblank			; two seconds of darkness
	subq.w	#1,Timer
	bne.s	.loop
	move.l	#RibbonPalette,FadeTarget	; fade the outline colours in
	move.l	#RibbonColours,FadeCopper
	move.w	#1,FadeCount
	move.w	#600,Timer
.loop2
	bsr.w	WaitVblank
	bsr.w	DrawRibbons
	eori.b	#1,StarDots
	beq.s	.skip
	bsr.w	FadeStep
.skip
	subq.w	#1,Timer
	bne.s	.loop2
.loop3
	bsr.w	WaitVblank
	bsr.w	DrawRibbons
	subq.w	#1,SmcRibbonLines+2		; fewer and fewer lines are drawn: wipe out
	bne.s	.loop3
	move.w	#$400,DMACON(a6)		; disable BLITTER-NASTY
	rts

	include	"copper/ribbons.s"
RibbonScreenH:
	dc.w	$0007
RibbonScreenL:
	dc.w	$16dc
RibbonPalette:
	dc.w	$0888,$0fff

InitRibbons:
	lea	RibbonCopper,a0
	move.l	#$7d09fffe,d0			; wait line 125
	move.l	#COLOR03<<16,d1
	move.w	#131,d2
.loop
	move.l	d1,(a0)+			; COLOR03 for each line
	move.l	d0,(a0)+
	addi.l	#$1000000,d0
	dbf	d2,.loop
	move.l	#$ffe1fffe,-4(a0)
	move.w	#COP2LCH,(a0)+
	move.w	#(CopLower-Image+ORIGIN)>>16,(a0)+
	move.w	#COP2LCL,(a0)+
	move.w	#(CopLower-Image+ORIGIN)&$ffff,(a0)+
	move.l	#COPJMP2<<16,(a0)+
	rts

DrawRibbons:
	eori.w	#$16dc,RibbonBplL1
	move.w	RibbonBplL1(pc),RibbonBplL2
	addi.w	#44,RibbonBplL2
; clear the hidden screen
	eori.w	#$16dc,RibbonScreenL
	move.l	RibbonScreenH(pc),a0
	WAITBLIT
	move.l	a0,BLTDPTH(a6)
	clr.w	BLTDMOD(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.w	#$2156,BLTSIZE(a6)		; 133 lines x 22 words
	lea	RibbonSine,a1			; sine table
	movem.w	RibbonPhases(pc),d0/d3/d6-d7

SmcRibbonLines:
	move.w	#132,d4				; patched: number of lines - 1
	move.w	#510,d5
	move.w	#44,a2
	move.w	#-4,a3
	move.w	#-2,a4
	WAITBLIT

.line:
* dot 1: sum of two sines
	move.w	2(a1,d0.w),d1
	add.w	$c(a1,d7.w),d1
	move.b	d1,d2
	lsr.w	#3,d1
	not.b	d2
	bchg.b	d2,0(a0,d1.w)			; XOR the dot
	move.w	$28(a1,d3.w),d1
	add.w	$38(a1,d6.w),d1
	move.b	d1,d2
	lsr.w	#3,d1
	not.b	d2
	bchg.b	d2,0(a0,d1.w)
	move.w	$20(a1,d3.w),d1
	add.w	8(a1,d7.w),d1
	move.b	d1,d2
	lsr.w	#3,d1
	not.b	d2
	bchg.b	d2,0(a0,d1.w)
	move.w	0(a1,d0.w),d1
	add.w	0(a1,d6.w),d1
	move.b	d1,d2
	lsr.w	#3,d1
	not.b	d2
	bchg.b	d2,0(a0,d1.w)
	move.w	$10(a1,d0.w),d1
	add.w	$18(a1,d6.w),d1
	move.b	d1,d2
	lsr.w	#3,d1
	not.b	d2
	bchg.b	d2,0(a0,d1.w)
	move.w	0(a1,d7.w),d1
	add.w	$18(a1,d6.w),d1
	move.b	d1,d2
	lsr.w	#3,d1
	not.b	d2
	bchg.b	d2,0(a0,d1.w)
	move.w	$40(a1,d7.w),d1
	add.w	$30(a1,d6.w),d1
	move.b	d1,d2
	lsr.w	#3,d1
	not.b	d2
	bchg.b	d2,0(a0,d1.w)
	move.w	$30(a1,d7.w),d1
	add.w	$20(a1,d6.w),d1
	move.b	d1,d2
	lsr.w	#3,d1
	not.b	d2
	bchg.b	d2,0(a0,d1.w)
	add.w	a2,a0
	addq.w	#2,d7				; advance on the sines
	add.w	a3,d6
	addq.w	#4,d0
	add.w	a4,d3
	and.w	d5,d7
	and.w	d5,d6
	and.w	d5,d0
	and.w	d5,d3
	dbf	d4,.line
; new phases
	lea	RibbonPhases(pc),a0
	addq.w	#6,(a0)
	and.w	d5,(a0)+
	addq.w	#4,(a0)
	and.w	d5,(a0)+
	addi.w	#-4,(a0)
	and.w	d5,(a0)+
	addi.w	#-2,(a0)
	and.w	d5,(a0)+
; fill the first plane into the second
	move.l	RibbonScreenH(pc),a0
	lea	$16ae(a0),a0
	move.l	a0,BLTAPTH(a6)			; source = destination - 1 line
	move.l	a0,BLTDPTH(a6)
	clr.w	BLTAMOD(a6)
	move.l	#$9f0001a,BLTCON0(a6)		; inclusive fill, descending
	move.w	#$2116,BLTSIZE(a6)		; 132 lines x 22 words
; scroll the colours up by one line
	lea	RibbonCopper+2,a0
	lea	$20(a0),a1
	move.w	#129,d0
.loop
	move.w	8(a0),(a0)
	addq.w	#8,a0
	dbf	d0,.loop
; fetch the colour of the new lines
	lea	RibbonRainbow,a0
	add.w	RibbonColourPos,a0
	move.w	#48,d1
	moveq	#21,d0
.loop2
	move.w	(a0)+,(a1)
	add.w	d1,a1
	dbf	d0,.loop2
	addq.w	#2,RibbonColourPos
	tst.b	RibbonStop
	beq.s	.skip
	cmpi.w	#$100,RibbonColourPos
	blt.s	.skip
	move.w	#254,RibbonColourPos
	rts
.skip
	andi.w	#$fe,RibbonColourPos
	rts
	dc.w	$0096
RibbonStop:
	dc.w	$0000
RibbonPhases:
	ds.w	4
