*----------------------------------------------------------------------
* src/endpart.s - the plotter: chaos game fractal and text
*----------------------------------------------------------------------
CopBlack:
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COLOR00,$0000
	dc.w	$ffff,$fffe			; end of list

EndPart:
	WAITBLIT
	bsr.w	WaitVblank
	move.l	#CopBlack,COP2LCH(a6)		; black screen
; clear the bitplanes
	move.l	#ChipScreen,BLTDPTH(a6)
	clr.w	BLTDMOD(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.w	#$80a8,BLTSIZE(a6)		; 514 lines x 40 words
	WAITBLIT
	bsr.w	WaitVblank
	move.l	#CopEndPart,COP2LCH(a6)		; new main copper list, replaces everything
	move.w	#300,Timer
	move.l	#EndTextHook,VblankHook		; text is handled by the interrupt
.loop
	bsr.w	WaitVblank			; plot for ever
	bsr.w	DrawChaos
	tst.b	EndPageDone			; time for a new page?
	beq.s	.loop
	bsr.w	PrintEndPage
	clr.b	EndPageDone
	bra.s	.loop

	rts

EndTextHook:
	tst.w	Timer
	beq.s	.skip
	subq.w	#1,Timer
	rts
.skip
	bra.w	EndTextFade
ChaosX:						; x of the three corners, then their y
	dc.w	0,0,0
	dc.w	0
ChaosY1:
	dc.w	0,0
ChaosScreens:					; triple buffer
	dc.l	ChipScreen
	dc.l	ChipScreen+10280
	dc.l	ChipScreen+20560

*----------------------------------------------------------------------
* The CHAOS GAME: start anywhere, then for ever pick one of three corners
* at random, go half way towards it, plot.  The dots form a Sierpinski
* triangle.  Two corners move with increasing speed, the triangle unfolds.
*----------------------------------------------------------------------
DrawChaos:
	movem.l	ChaosScreens(pc),d0-d2
; three screens: one is displayed (twice, the copy is moved by one line and
; one pixel), one is drawn and one is cleared
	move.l	d0,d3
	move.l	d1,d0
	move.l	d2,d1
	move.l	d3,d2
	movem.l	d0-d2,ChaosScreens
	move.w	d0,EndBplL1
	addi.w	#40,d0
	move.w	d0,EndBplL2
	swap	d0
	move.w	d0,EndBplH1
	move.w	d0,EndBplH2
	WAITBLIT14
	move.l	d2,BLTDPTH(a6)
	clr.w	BLTDMOD(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.w	#$4054,BLTSIZE(a6)		; 257 lines x 20 words
	move.l	d1,a0
	move.w	#3499,d7			; 3500 iterations
	clr.w	ChaosCount
	lea	ChaosX(pc),a1

SmcChaosY:
	addi.w	#1,8(a1)			; patched: increment grows by 1 every frame

SmcChaosX:
	addi.w	#1,(a1)				; patched: same
	addq.w	#1,SmcChaosY+2
	addq.w	#1,SmcChaosX+2
	cmpi.w	#52,SmcChaosY+2
	blt.s	.skip
; limit reached: start again
	move.w	#656,d0
	move.w	#38,d1
	move.w	d0,ChaosX
	move.w	d0,ChaosY1
	move.w	d1,SmcChaosY+2
	move.w	d1,SmcChaosX+2
.skip
	move.w	#160,d4				; start position
	move.w	#200,d5
	move.w	#$8ec1,d6			; random seed
	move.w	#255,a2
	move.w	#319,a3
	lea	VHPOSR(a6),a4			; raster position = source of randomness

.next:
	move.w	(a4),d0				; random number
	muls.w	d6,d0
	lsr.w	#1,d0
	add.w	d0,d6
	lsr.w	#1,d6
	andi.w	#6,d0				; corner 0, 2 or 4
	cmpi.w	#6,d0
	blt.s	.skip2
	subq.w	#2,d0
.skip2
	add.w	0(a1,d0.w),d4			; half way to the corner
	add.w	6(a1,d0.w),d5
	lsr.w	#1,d4
	lsr.w	#1,d5
	addq.w	#1,ChaosCount
	cmpi.w	#6,ChaosCount			; the first points are not on the figure yet
	blt.s	.next
	cmp.w	a3,d4
	bhi.s	.skip3
	cmp.w	a2,d5
	bhi.s	.skip3
	move.w	d4,d0
	move.w	d5,d1
	mulu.w	#40,d1				; plot
	move.w	d0,d2
	asr.w	#3,d0
	add.w	d0,d1
	not.b	d2
	bset.b	d2,0(a0,d1.w)
.skip3
	dbf	d7,.next
	rts
EndPageDone:
	dc.w	$0000

*----------------------------------------------------------------------
* Fade the text in, wait, fade it out.  Runs in the interrupt.
*----------------------------------------------------------------------
EndTextFade:
	tst.b	EndFadeCount
	beq.s	.wait
	move.l	#EndBrightPalette,FadeTarget
	move.l	#EndTextColours,FadeCopper
	move.w	#11,FadeCount
	bsr.w	FadeStep
	subq.b	#1,EndFadeCount
	rts

.wait:
	tst.w	EndTextTime
	beq.s	.done
	cmpi.w	#16,EndTextTime
	bgt.s	.skip
	move.l	#EndDarkPalette,FadeTarget
	move.l	#EndTextColours,FadeCopper
	move.w	#11,FadeCount
	bsr.w	FadeStep
.skip
	subq.w	#1,EndTextTime
	rts

.done:
	st	EndPageDone
	rts
EndTextPos:					; position of the last page, to erase it
	dc.l	$00077878
EndTextLines:
	dc.w	$0101

*----------------------------------------------------------------------
* Print the next page at a random height: every line is centred; lines with an
* odd number of characters are shifted by 4 pixels with the blitter.
*----------------------------------------------------------------------
PrintEndPage:
	move.l	EndTextPos,a0
	moveq	#0,d0
	move.w	EndTextLines(pc),d0
	mulu.w	#40,d0
	add.l	a0,d0
.loop
	clr.l	(a0)+
	cmp.l	d0,a0
	bcs.s	.loop
	move.l	EndTextPtr(pc),a0		; first byte: number of lines
	move.l	#EndTextScreen,d7
	moveq	#0,d1
	move.b	(a0)+,d1
	mulu.w	#9,d1
	move.w	d1,EndTextLines
	move.w	VHPOSR(a6),d0			; random y position
	muls.w	EndRandom(pc),d0
	add.w	d0,EndRandom
	andi.w	#$1ff,EndRandom
	addq.w	#1,EndRandom
	lsr.w	#3,d0
	andi.w	#$7f,d0
	move.w	d0,d2
	add.w	d1,d2
	addi.w	#20,d0
	mulu.w	#40,d0
	add.l	d0,d7
	move.l	d7,EndTextPos
	lea	EndGlyphs-$40,a4
	lea	EndFont,a1
	move.l	#$49f00000,d5
	move.w	#532,d4

.line:
	moveq	#0,d0
	move.l	a0,d1
.loop2
	addq.b	#1,d0				; measure the line
	tst.b	(a0)+
	bpl.s	.loop2
	moveq	#0,d6
	lsr.w	#1,d0				; length/2, odd?
	scs	d6
	subi.w	#20,d0
	neg.w	d0
	add.b	d6,d0
	move.l	d7,a2
	add.w	d0,a2
	move.l	d1,a0

.char:
	moveq	#0,d0				; $ff = end of line, $fe = end of page
	move.b	(a0)+,d0
	bpl.w	.print
	cmpi.b	#-1,d0
	bne.w	.special
	tst.b	d6
	beq.s	.skip
; shift this line right by 4 pixels
	WAITBLIT
	move.l	d5,BLTCON0(a6)
	move.l	d7,BLTAPTH(a6)
	move.l	d7,BLTDPTH(a6)
	clr.l	BLTAMOD(a6)
	move.w	d4,BLTSIZE(a6)
.skip
	addi.l	#360,d7
	bra.w	.line

.special:
	cmpi.b	#-2,d0
	bne.s	.restart
.loop3
	move.l	a0,EndTextPtr
	move.w	#275,EndTextTime
	tst.b	d6
	beq.s	.fadein
	WAITBLIT
	move.l	d5,BLTCON0(a6)
	move.l	d7,BLTAPTH(a6)
	move.l	d7,BLTDPTH(a6)
	clr.l	BLTAMOD(a6)
	move.w	d4,BLTSIZE(a6)

.fadein:
	move.b	#16,EndFadeCount
	rts

.restart:
	move.l	#EndText,a0
	bra.s	.loop3

.print:
	cmpi.b	#32,d0
	beq.s	.skip2
	add.w	d0,d0
	move.w	0(a4,d0.w),d0
	lea	0(a1,d0.w),a5
	move.l	a2,a3
	moveq	#7,d0
	move.w	#40,d1				; 80 bytes per line in the font
	move.w	d1,d2
	add.w	d2,d2
.loop4
	move.b	(a5),(a3)
	add.w	d2,a5
	add.w	d1,a3
	dbf	d0,.loop4
.skip2
	addq.w	#1,a2
	bra.w	.char
EndRandom:
	dc.w	$0000
EndTextTime:
	dc.w	$0000
ChaosCount:
	dc.w	$0000
