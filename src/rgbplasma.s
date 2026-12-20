*----------------------------------------------------------------------
* src/rgbplasma.s - blitter/copper RGB plasma
* The final plasma: 47 x 130 blocks in 4096 colours.  One copper MOVE takes 8
* pixels.  The bitplane holds the fixed pattern $ff00, so that COLOR00 and
* COLOR01 are displayed alternately, 8 pixels each: while one is visible the
* copper loads the other.  The BLITTER writes the colours directly into the
* copper list: D = A OR B OR C, where A, B and C are three positions in the
* same red ramp, shifted by 8, 4 and 0 bits = blue, green and red.
*----------------------------------------------------------------------

ShowRgbPlasma:
	move.w	#$8400,DMACON(a6)		; enable BLITTER-NASTY
	move.l	#CopBlank,d0
	bsr.w	SetPartCopper
	bsr.w	WaitVblank
	bsr.w	InitRgbPlasma
	bsr.w	DrawRgbPlasma
	bsr.w	RunPlasmaSet			; five sets of parameters
	bsr.w	RunPlasmaSet
	bsr.w	RunPlasmaSet
	bsr.w	RunPlasmaSet
	bsr.w	RunPlasmaSet
	move.w	#$400,DMACON(a6)		; disable BLITTER-NASTY
	rts

InitRgbPlasma:
	move.l	#StripePattern,d0		; address of the $ff00 pattern
	move.w	d0,RgbBplL
	swap	d0
	move.w	d0,RgbBplH
	move.l	#RgbPlasmaCopA,d0
	move.l	#RgbPlasmaCopB,d1
	lea	RgbCopPtrs(pc),a0
	move.l	d0,(a0)+
	move.l	d1,(a0)
; generate 130 lines of copper code
	move.l	RgbCopPtrs(pc),a0
	move.l	#$7c21ff3e,d0
	move.l	#COLOR00<<16,d1
	move.l	#COLOR01<<16,d2
	move.l	#$fe21ff3e,d4
	move.l	#BPLCON0<<16,d5			; serves as "one line down" for the WAIT and as "BPLCON0 = 0"
	move.l	#BPLCON1<<16,d6
.loop
	add.l	d5,d0
	move.l	d0,(a0)+			; WAIT, patched every frame
	move.l	d6,(a0)+
	moveq	#22,d3
.loop2
	move.l	d2,(a0)+
	move.l	d1,(a0)+
	dbf	d3,.loop2
	move.l	d2,(a0)+
	cmp.l	d4,d0
	bne.s	.loop
	add.l	d5,d0
	move.l	d0,(a0)+
	move.l	d5,(a0)+
	move.l	d1,(a0)+
; the rest of the list
	move.l	#$ffdffffe,(a0)+		; wait line 255
	move.l	#SPR0DATA<<16,(a0)+
	move.l	#SPR0DATB<<16,(a0)+
	move.l	#SPR1DATA<<16,(a0)+
	move.l	#SPR1DATB<<16,(a0)+
	move.l	#SPR2DATA<<16,(a0)+
	move.l	#SPR2DATB<<16,(a0)+
	move.l	#SPR3DATA<<16,(a0)+
	move.l	#SPR3DATB<<16,(a0)+
	move.w	#COP2LCH,(a0)+
	move.w	#(CopLower-Image+ORIGIN)>>16,(a0)+
	move.w	#COP2LCL,(a0)+
	move.w	#(CopLower-Image+ORIGIN)&$ffff,(a0)+
	move.l	#COPJMP2<<16,(a0)+
	moveq	#-2,d0
	move.l	d0,(a0)
	move.l	RgbCopPtrs(pc),a0
	move.l	RgbCopPtrs+4(pc),a1
.loop3
	move.l	(a0),(a1)+			; make a copy for double buffering
	cmp.l	(a0)+,d0
	bne.s	.loop3
; black ramp
	lea	PlasmaRamp,a0
	move.w	#255,d0
.loop4
	clr.l	(a0)+
	dbf	d0,.loop4
	rts

*----------------------------------------------------------------------
* Show one set of parameters: fade in, run, fade out.
*----------------------------------------------------------------------
RunPlasmaSet:
	lea	PlasmaSets(pc),a0
	add.l	PlaSetOffset(pc),a0
	addi.l	#32,PlaSetOffset
; the parameters are poked into the instructions of DrawRgbPlasma
	move.w	(a0)+,SmcPla1+2
	move.w	(a0)+,SmcPla4+2
	move.w	(a0)+,SmcPla9+2
	move.w	(a0)+,SmcPla12+2
	move.w	(a0)+,SmcPla2+2
	move.w	(a0)+,SmcPla5+2
	move.w	(a0)+,SmcPla8+2
	move.w	(a0)+,SmcPla11+2
	move.w	(a0)+,SmcPla3+2
	move.w	(a0)+,SmcPla6+2
	move.w	(a0)+,SmcPla7+2
	move.w	(a0)+,SmcPla10+2
	move.w	(a0)+,SmcPlaWave1+2
	move.w	(a0)+,SmcPlaWave2+2
	move.w	(a0)+,SmcPla13+2
	move.w	(a0)+,SmcPla14+2
	lea	PlaWavePhase1(pc),a0
	moveq	#7,d0
.loop
	clr.w	(a0)+
	dbf	d0,.loop
	move.l	#CopRgbPlasma,d0
	bsr.w	SetPartCopper
	move.w	#16,Timer
.loop2
	bsr.w	WaitVblank
	bsr.w	DrawRgbPlasma
	bsr.w	WaitVblank
	bsr.w	DrawRgbPlasma
	bsr.w	FadeRampIn
	btst.b	#6,CIAAPRA			; left mouse button: next one
	beq.s	.skip
	subq.w	#1,Timer
	bne.s	.loop2
	move.w	#250,Timer
.loop3
	bsr.w	WaitVblank
	bsr.w	DrawRgbPlasma
	btst.b	#6,CIAAPRA
	beq.s	.skip
	subq.w	#1,Timer
	bne.s	.loop3
.skip
	move.w	#16,Timer
.loop4
	bsr.w	WaitVblank
	bsr.w	DrawRgbPlasma
	bsr.w	WaitVblank
	bsr.w	DrawRgbPlasma
	bsr.w	FadeRampOut			; fade out
	subq.w	#1,Timer
	bne.s	.loop4
	rts

*----------------------------------------------------------------------
* Darken the colour ramp by one step.
*----------------------------------------------------------------------
FadeRampOut:
	lea	PlasmaRampUsed,a0
	moveq	#29,d0
	move.w	#$100,d1
.loop
	tst.w	(a0)
	beq.s	.skip
	sub.w	d1,(a0)
	move.w	(a0),2(a0)
	move.w	(a0),4(a0)
	move.w	(a0),6(a0)
	move.w	(a0),8(a0)
	move.w	(a0),$a(a0)
	move.w	(a0),$c(a0)
	move.w	(a0),$e(a0)
.skip
	add.w	#16,a0
	dbf	d0,.loop
	rts

*----------------------------------------------------------------------
* Brighten it: a triangle 0..15..0, every intensity 8 times.
*----------------------------------------------------------------------
FadeRampIn:
	lea	PlasmaRampUsed,a0
	moveq	#29,d0
	move.w	#$100,d1
	move.w	d1,d2
	move.w	d1,d3
	move.w	#$f00,d4
.loop
	cmp.w	(a0),d1
	beq.s	.skip
	add.w	d3,(a0)
	move.w	(a0),2(a0)
	move.w	(a0),4(a0)
	move.w	(a0),6(a0)
	move.w	(a0),8(a0)
	move.w	(a0),$a(a0)
	move.w	(a0),$c(a0)
	move.w	(a0),$e(a0)
.skip
	add.w	#16,a0
	cmp.w	d4,d1
	bne.s	.skip2
	neg.w	d2
.skip2
	add.w	d2,d1
	dbf	d0,.loop
	rts

*----------------------------------------------------------------------
* Draw one frame.
*----------------------------------------------------------------------
DrawRgbPlasma:
* swap the copper lists
	movem.l	RgbCopPtrs(pc),d0-d1
	exg	d0,d1
	movem.l	d0-d1,RgbCopPtrs
	move.w	d1,RgbCopL
	swap	d1
	move.w	d1,RgbCopH
; horizontal sine distortion: change the position of the WAIT (4 pixel steps)
; and BPLCON1 (1 pixel steps) of each line
	move.l	RgbCopPtrs(pc),a0
	lea	WaveWait1(pc),a1
	lea	WaveScroll1(pc),a2
	lea	WaveWait2(pc),a3
	lea	WaveScroll2(pc),a4

SmcPlaWave1:
	move.w	#7,d2

SmcPlaWave2:
	move.w	#5,d6
	move.w	#196,d3				; 196 bytes per line
	move.w	#255,d4
	move.w	PlaWavePhase1(pc),d0
	move.w	PlaWavePhase2(pc),d5
	move.w	#129,d1
	addq.w	#1,a0

.line:
	move.b	0(a1,d0.w),d7
	add.b	0(a3,d5.w),d7
	move.b	d7,(a0)				; horizontal position of the WAIT
	move.b	0(a2,d0.w),d7
	add.b	0(a4,d5.w),d7
	move.b	d7,6(a0)			; scroll value
	add.w	d3,a0
	add.w	d2,d0
	add.w	d6,d5
	and.w	d4,d0
	and.w	d4,d5
	dbf	d1,.line
; fill 47 columns of 130 colours
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	#$8ffe4000,BLTCON0(a6)		; BLTCON0/1: A>>8, B>>4, D = A OR B OR C
	move.l	#0,BLTCMOD(a6)
	move.l	#$c2,BLTAMOD(a6)
	lea	PlasmaSine(pc),a1
	lea	PlasmaRamp,a2
	movem.w	PlaPhaseRed1(pc),d2/d5
	movem.w	PlaPhaseGreen1(pc),d1/d4
	movem.w	PlaPhaseBlue1(pc),d0/d3
	move.w	#1022,d6
	move.l	RgbCopPtrs(pc),a0
	lea	$a(a0),a0
	moveq	#46,d7

.columns:
	WAITBLIT
	move.l	a2,BLTAPTH(a6)
	move.l	a2,BLTBPTH(a6)
	move.l	a2,BLTCPTH(a6)
	move.l	a0,BLTDPTH(a6)

PlasmaColumn:
	move.w	a2,a3				; low words are enough, the ramp
	move.w	a2,a4				; does not cross a 64 KB boundary
	move.w	a2,a5
	add.w	0(a1,d0.w),a3			; blue = sin + sin, and so on
	add.w	0(a1,d1.w),a4
	add.w	0(a1,d2.w),a5
	add.w	0(a1,d3.w),a3
	add.w	0(a1,d4.w),a4
	add.w	0(a1,d5.w),a5
	WAITBLIT
	move.w	a3,BLTAPTL(a6)			; blue
	move.w	a4,BLTBPTL(a6)			; green
	move.w	a5,BLTCPTL(a6)
	move.w	a0,BLTDPTL(a6)
	move.w	#$2081,BLTSIZE(a6)		; 130 lines x 1 word
	addq.w	#4,a0

SmcPla1:
	addi.w	#6,d0

SmcPla2:
	addi.w	#12,d1

SmcPla3:
	addi.w	#12,d2

SmcPla4:
	addi.w	#18,d3

SmcPla5:
	addi.w	#4,d4

SmcPla6:
	addi.w	#4,d5
	and.w	d6,d0
	and.w	d6,d1
	and.w	d6,d2
	and.w	d6,d3
	and.w	d6,d4
	and.w	d6,d5
	dbf	d7,PlasmaColumn

SmcPla7:
* move the six sine phases
	addi.w	#4,PlaPhaseRed1

SmcPla8:
	addi.w	#2,PlaPhaseGreen1

SmcPla9:
	addi.w	#4,PlaPhaseBlue1

SmcPla10:
	addi.w	#6,PlaPhaseRed2

SmcPla11:
	addi.w	#4,PlaPhaseGreen2

SmcPla12:
	addi.w	#10,PlaPhaseBlue2
	move.l	#$3fe03fe,d0
	and.l	d0,PlaPhaseRed1
	and.l	d0,PlaPhaseGreen1
	and.l	d0,PlaPhaseBlue1

SmcPla13:
	addi.w	#6,PlaWavePhase1

SmcPla14:
	addi.w	#6,PlaWavePhase2
	andi.l	#$fe00fe,PlaWavePhase1
	rts
