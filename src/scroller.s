*----------------------------------------------------------------------
* src/scroller.s - bottom scroller, runs in the interrupt
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Shift the 3 bitplane scroll area left by 2 pixels with one ascending blit
* that starts one word further and uses a shift of 14, then print a new
* 32 pixel wide character every 16 frames.
*----------------------------------------------------------------------
BottomScroller:
	WAITBLIT
	move.l	#ScrollBuffer+2,BLTAPTH(a6)
	move.l	#ScrollBuffer,BLTDPTH(a6)
	move.l	#$20002,BLTAMOD(a6)
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	#$e9f00000,BLTCON0(a6)		; A->D, shift right 14 = left 2
	move.w	#$fd9,BLTSIZE(a6)		; 21 lines x 3 planes
	addq.b	#2,ScrollCount
	cmpi.b	#34,ScrollCount			; 34/2 = 16 pixels + 1
	beq.s	.newchar
	WAITBLIT
	rts

.newchar:
	clr.b	ScrollCount
	move.l	ScrollTextPtr(pc),a0
	moveq	#0,d0
	move.b	(a0)+,d0
	bne.s	.skip
; end of the text: restart
	move.l	#ScrollText,ScrollTextPtr
	bra.s	.newchar
.skip
	move.l	a0,ScrollTextPtr
	subi.b	#32,d0
	lea	ScrollGlyphs(pc),a0
	add.w	d0,d0
	move.w	0(a0,d0.w),d0
	lea	ScrollFont,a1			; 320x256 picture with 3 interleaved planes
	lea	0(a1,d0.w),a1
	lea	ScrollBuffer+46,a0
	moveq	#62,d0				; 21 lines x 3 planes
	WAITBLIT
.loop
	move.l	(a1),(a0)
	add.w	#40,a1
	add.w	#52,a0
	dbf	d0,.loop
	rts
ScrollTextPtr:
	dc.l	ScrollText

*----------------------------------------------------------------------
* Water reflection: below the text the copper gives every line its own modulo.
* +112 would show the next line; -200 goes one line back, so the text appears
* upside down (mirror), and -356 goes two lines back (squeezed mirror).
* Rotating these values through the list makes the reflection ripple.
*----------------------------------------------------------------------
RippleReflection:
	lea	RippleModulos(pc),a0
	moveq	#13,d0
.loop
	move.w	$c(a0),(a0)			; move all the modulos one line up
	move.w	$10(a0),4(a0)
	lea	$c(a0),a0
	dbf	d0,.loop
	move.l	RipplePtr(pc),a1
	move.w	(a1)+,d0
	bne.s	.skip
	move.l	#RippleTable,RipplePtr
	bra.s	RippleReflection
.skip
	move.l	a1,RipplePtr
	move.w	d0,(a0)
	move.w	d0,4(a0)
	rts
RipplePtr:
	dc.l	RippleTable
