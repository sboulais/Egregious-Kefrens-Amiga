*----------------------------------------------------------------------
* src/main.s - startup, sequencer, interrupt, screens shared by all parts
* The demo owns the machine: no AmigaDOS call is ever made.  a6 points to the
* custom chips ($dff000) in every routine.
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Entry point.  Set up memory, hijack the vertical blank interrupt and
* run all the parts one after the other.
*----------------------------------------------------------------------
Start:
	move.l	#StackTop,sp
	bsr.w	MusicInit
; clear the scroller buffer
	lea	ScrollBuffer,a0
	lea	BubbleSprites,a1
.loop
	clr.l	(a0)+
	cmp.l	a1,a0
	bcs.s	.loop
; mirror the x coordinate of every point of the vector font
	lea	VectorFontX,a0
.loop2
	neg.w	(a0)+
	addq.w	#2,a0
	cmp.l	#CopEndPart,a0
	bcs.s	.loop2
	lea	CUSTOM,a6
	clr.l	$0.w				; keep address 0 clean
; remember DMACON / INTENA for the (never reached) clean exit
	move.w	DMACONR(a6),d0
	or.w	d0,SavedDmacon
	move.w	INTENAR(a6),d0
	or.w	d0,SavedIntena
	move.w	#$7fff,d0
	bsr.w	WaitVblank
	move.w	d0,DMACON(a6)
	move.w	d0,INTENA(a6)
	move.l	VEC_LEVEL3.w,SavedLevel3	; the only system vector that is patched
	move.l	#VblankIrq,VEC_LEVEL3.w
	move.w	#$83e0,DMACON(a6)		; set MASTER+BITPLANE+COPPER+BLITTER+SPRITE
	move.w	#$c020,INTENA(a6)		; set INTEN+VERTB
	bsr.w	ShowTitlePicture		; "EGREGIOUS" title picture
	bsr.w	ShowCredits			; names of the authors, filled vectors
	bsr.w	OpenMainScreen			; bars, KEFRENS logo, main screen layout
	st	ScrollerOn			; the VBL now runs the bottom scroller
	bsr.w	InitBubbles
	bsr.w	ShowTextPage			; "Welcome to this..."
	bsr.w	ShowVectorScroll		; perspective scroller "EGREGIOUS"
	bsr.w	ShowTextPage			; "Okay.. lets start"
	bsr.w	ShowStarbox			; 300 dots in 2 bitplanes
	bsr.w	ShowTextPage			; "How about some color-effects!"
	bsr.w	ShowPlasma			; 4 bitplanes one-pixel plasma
	bsr.w	ShowTextPage			; "Demoes without filled vector.."
	bsr.w	ShowCube			; cube with vector objects on its faces
	bsr.w	ShowRibbons			; blitter filled sine ribbons
	bsr.w	ShowTextPage			; "But now it is time for.."
	bsr.w	ShowRubberCube			; light sourced rubber cube
	bsr.w	ShowTextPage			; "And even more !!.."
	bsr.w	ShowPyramids			; transparent pyramid bobs
	bsr.w	ShowTextPage			; "I hope you remember.."
	bsr.w	ShowWavePicture			; title picture on a sine wave
	bsr.w	ShowGreetings			; greetings in perspective
	bsr.w	ShowVectorScroll		; perspective scroller "LETS HAVE SOME MORE PLASMA"
	bsr.w	ShowRgbPlasma			; blitter + copper RGB plasma
; wait three seconds, then close the main screen
	move.w	#150,Timer
.loop3
	bsr.w	WaitVblank
	subq.w	#1,Timer
	bne.s	.loop3
	move.w	#$200,ScrollerBplcon		; switch the bottom scroller off
; squeeze the copper bars together
.loop4
	bsr.w	WaitVblank
	lea	CopLower(pc),a0
	cmpi.b	#52,(a0)
	bge.s	.skip
	addq.b	#1,(a0)
.skip
	cmpi.b	#52,$c(a0)
	bge.s	.skip2
	addq.b	#1,$c(a0)
.skip2
	cmpi.b	#52,$14(a0)
	bge.s	.skip3
	addq.b	#1,$14(a0)
.skip3
	cmpi.b	#52,$1c(a0)
	bge.s	.skip4
	addq.b	#1,$1c(a0)
.skip4
	cmpi.b	#52,$24(a0)
	bge.s	.skip5
	addq.b	#1,$24(a0)
.skip5
	cmpi.b	#52,$2c(a0)
	bge.s	.skip6
	addq.b	#1,$2c(a0)
.skip6
	cmpi.b	#52,$34(a0)
	bge.s	.skip7
	addq.b	#1,$34(a0)
.skip7
	lea	UpperBar,a0
	subq.b	#1,(a0)
	subq.b	#1,8(a0)
	subq.b	#1,$10(a0)
	subq.b	#1,$18(a0)
	subq.b	#1,$20(a0)
	subq.b	#1,$28(a0)
	cmpi.b	#108,(a0)
	bgt.s	.skip8
	subq.b	#1,LogoBottom			; shrink the logo from below..
.skip8
	cmpi.b	#31,(a0)
	bgt.s	.skip9
	subq.b	#1,LogoTop			; ..and then from above
.skip9
	cmpi.b	#2,(a0)
	bne.w	.loop4
	clr.b	ScrollerOn
	bsr.w	EndPart				; plotter end part, never returns
; Clean exit.  EndPart loops forever, so nothing below is ever executed;
; it would not work either: SavedStack is never written.
	WAITBLIT14
	move.w	#$7fff,d0
	bsr.w	WaitVblank
	move.w	d0,DMACON(a6)
	move.w	d0,INTENA(a6)
	move.w	d0,INTREQ(a6)
	move.l	SavedLevel3(pc),VEC_LEVEL3.w
	move.w	SavedDmacon(pc),DMACON(a6)
	move.w	SavedIntena(pc),INTENA(a6)
	clr.w	COPJMP1(a6)
	bsr.w	MusicStop
	move.l	SavedStack(pc),sp		; NOT initialised by Start!
	rts

*----------------------------------------------------------------------
* Fade the 32 colour title picture in, show it for 7 seconds, fade it out.
*----------------------------------------------------------------------
ShowTitlePicture:
	move.l	#CopTitle,COP2LCH(a6)		; picked up by the copinit list of the system
	clr.w	COPJMP2(a6)			; strobe: start it right now
	move.l	#TitlePalette,FadeTarget	; 31 colours
	move.l	#TitleColours,FadeCopper
	move.w	#30,FadeCount
; fade in: 16 steps, one every three frames
	move.w	#16,Timer
.loop
	bsr.w	WaitVblank
	bsr.w	WaitVblank
	bsr.w	WaitVblank
	bsr.w	FadeStep
	subq.w	#1,Timer
	bne.s	.loop
	move.w	#346,Timer			; 346 frames = 7 seconds
.loop2
	bsr.w	WaitVblank
	subq.w	#1,Timer
	bne.s	.loop2
; fade out
	move.l	#BlackPalette,FadeTarget
	move.w	#16,Timer
.loop3
	bsr.w	WaitVblank
	bsr.w	WaitVblank
	bsr.w	WaitVblank
	bsr.w	FadeStep
	subq.w	#1,Timer
	bne.s	.loop3
	rts
BarSpeed:					; current speed of the opening/closing animation
	dc.b	$03
BarToggle:					; halves the rate of the deceleration
	dc.b	$00

*----------------------------------------------------------------------
* Opening animation: a bar falls from the top and bounces, the logo is
* uncovered by moving the top of the display window, the bar flashes.
*----------------------------------------------------------------------
OpenMainScreen:
	move.l	#CopOpening,COP2LCH(a6)
.loop
	bsr.w	WaitVblank
.loop2
	cmpi.b	#$e0,VHPOSR(a6)			; wait until the raster has passed line 224
	bne.s	.loop2
; move the six WAITs of the bar down
	lea	CopBar(pc),a0
	cmpi.b	#118,(a0)			; reached line $76?
	beq.s	.skip2
	move.b	BarSpeed(pc),d0
	add.b	d0,(a0)
	add.b	d0,8(a0)
	add.b	d0,$10(a0)
	add.b	d0,$18(a0)
	add.b	d0,$20(a0)
	add.b	d0,$28(a0)
; decelerate in two steps
	cmpi.b	#112,(a0)
	beq.s	.skip
	cmpi.b	#96,(a0)
	bne.s	.loop
.skip
	subq.b	#1,BarSpeed
	bra.s	.loop
.skip2
	move.w	#50,Timer
.loop3
	bsr.w	WaitVblank
	subq.w	#1,Timer
	bne.s	.loop3
; flash, three frames per copper list
.loop4
	bsr.w	WaitVblank
	bsr.w	WaitVblank
	bsr.w	NextFlashList
	tst.w	FlashDone
	beq.s	.loop4
	move.w	#50,Timer
.loop5
	bsr.w	WaitVblank
	subq.w	#1,Timer
	bne.s	.loop5
	clr.w	FlashDone
	move.w	#$5200,OpenBplcon		; logo on: 5 bitplanes
	move.b	#4,BarSpeed
; raise the display window line by line
.loop6
	bsr.w	WaitVblank
.loop7
	cmpi.b	#$76,VHPOSR(a6)
	bcs.s	.loop7
	move.b	BarSpeed(pc),d0
	sub.b	d0,OpenDiwstrt			; change the vertical start in DIWSTRT
	cmpi.b	#46,OpenDiwstrt
	bgt.s	.skip3
	eori.b	#1,BarToggle
	bne.s	.skip3
	subq.b	#1,BarSpeed
	beq.s	.skip4
.skip3
	cmpi.b	#30,OpenDiwstrt
	bne.s	.loop6
.skip4
	move.b	#30,OpenDiwstrt
; second flash
	move.w	#50,Timer
.loop8
	bsr.w	WaitVblank
	subq.w	#1,Timer
	bne.s	.loop8
.loop9
	bsr.w	WaitVblank
	bsr.w	WaitVblank
	bsr.w	NextFlashList
	tst.w	FlashDone
	beq.s	.loop9
	bsr.w	ExpandMasks
; let the lower bars slide into place
.loop10
	bsr.w	WaitVblank
	move.l	#CopMain,COP2LCH(a6)
	clr.w	COPJMP2(a6)
	lea	CopLower(pc),a0
	subq.b	#1,$c(a0)
	subq.b	#1,$14(a0)
	subq.b	#1,$1c(a0)
	subq.b	#1,$24(a0)
	subq.b	#1,$2c(a0)
	subq.b	#1,$34(a0)
	subq.b	#1,(a0)
	bne.s	.loop10
	move.w	#$3200,ScrollerBplcon		; scroller on: 3 bitplanes
	rts

*----------------------------------------------------------------------
* Link the next list of the flash animation into the main copper list.
*----------------------------------------------------------------------
NextFlashList:
	move.l	FlashListPtr(pc),a0
	tst.l	(a0)
	bpl.s	.skip
	move.l	(a0)+,FlashDone			; -1: end of the sequence
	move.l	a0,FlashListPtr
	rts
.skip
	move.w	(a0)+,OpenNextH			; COP2LCH
	move.w	(a0)+,OpenNextL			; COP2LCL
	move.l	a0,FlashListPtr
	rts

*----------------------------------------------------------------------
* Print a page of text, letter by letter, dissolving every letter through
* four masks; the bubbles rise behind it.  TextPtr keeps its position, so
* each call shows the next page.
*----------------------------------------------------------------------
ShowTextPage:
	WAITBLIT
	bsr.w	WaitVblank
	bsr.w	InitBubbles
	st	BubblesOn
	clr.w	ColourSteps
; reset the printer
	move.l	#ChipScreen,d0
	move.l	d0,TextDest
	move.l	d0,TextLineDest
	move.w	#448,DissolveStep
	clr.w	ColourPause
	move.w	#16,ColourSteps
	clr.w	ColourToggle
; reset the bubble colours
	move.l	#BubbleColours,FadeCopper
	move.l	#BubbleBlue,FadeTarget
	move.w	#2,FadeCount
	bsr.w	ClearTextScreen
	move.l	#CopTextPage,d0
	bsr.w	SetPartCopper
; one step of the printer per frame, after a pause of 60 frames
	clr.w	FrameCount
	clr.b	TextPageDone
.loop
	bsr.w	WaitVblank
	bsr.w	CycleBubbleColours
	cmpi.w	#60,FrameCount
	blt.s	.skip
	bsr.w	PrintStep
.skip
	tst.b	TextPageDone
	beq.s	.loop
; leave the finished page for 3 seconds
	move.w	#150,Timer
.loop2
	bsr.w	WaitVblank
	bsr.w	CycleBubbleColours
	subq.w	#1,Timer
	bne.s	.loop2
; wipe the page from both ends
	bsr.w	InitWipe
.loop3
	bsr.w	WaitVblank
	bsr.w	CycleBubbleColours
	bsr.w	WipeStep
	tst.w	WipeDone
	beq.s	.loop3
; fade the bubbles to black
	move.l	#BubbleColours,FadeCopper
	move.l	#BlackPalette,FadeTarget
	move.w	#11,FadeCount
	move.w	#16,Timer
.loop4
	bsr.w	WaitVblank
	bsr.w	WaitVblank
	bsr.w	FadeStep
	subq.w	#1,Timer
	bne.s	.loop4
; disable the sprites by clearing their pointers
	clr.b	BubblesOn
	lea	CopMain,a0
	moveq	#7,d0
.loop5
	clr.w	2(a0)
	clr.w	6(a0)
	addq.l	#8,a0
	dbf	d0,.loop5
	rts
VblankHook:					; optional routine called by the interrupt
	dc.l	$00000000
ScrollerOn:
	dc.b	$00
BubblesOn:
	dc.b	$00
Timer:						; general purpose frame counter of the parts
	dc.w	$0000
FrameCount:					; incremented by the interrupt, cleared by the parts
	dc.w	$0000
SavedStack:					; user stack at startup (never set)
	dc.l	$00000000
SavedLevel3:
	dc.l	$00000000
SavedDmacon:
	dc.w	$8000
SavedIntena:
	dc.w	$c000

*----------------------------------------------------------------------
* Wait for the start of the next frame: first until the raster is below line
* 255 (bit 8 of the vertical position set), then until it wraps to 0.
*----------------------------------------------------------------------
WaitVblank:
	tst.b	5(a6)
	beq.s	WaitVblank
.loop
	tst.b	5(a6)
	bne.s	.loop
	rts

*----------------------------------------------------------------------
* Level 3 interrupt: bubbles, hook, scroller and music, once per frame.
*----------------------------------------------------------------------
VblankIrq:
	addq.w	#1,FrameCount
	movem.l	d0-d7/a0-a6,-(sp)
	lea	CUSTOM,a6
	tst.b	BubblesOn
	beq.s	.skip
	bsr.w	MoveBubbles			; move the bubble sprites
.skip
	tst.l	VblankHook
	beq.s	.skip2
	move.l	VblankHook(pc),a0
	jsr	(a0)				; only used by the end part
.skip2
	tst.b	ScrollerOn
	beq.s	.skip3
	bsr.w	BottomScroller			; bottom scroller
	bsr.w	RippleReflection		; its rippling reflection
.skip3
	bsr.w	MusicPlay			; replay routine
	move.w	#$20,INTREQ(a6)			; acknowledge VERTB
	movem.l	(sp)+,d0-d7/a0-a6
	rte

*----------------------------------------------------------------------
* Chain a part's copper list (d0) into the main list.  The main list ends
* with a COPJMP2 to it, and it ends itself with a jump to CopLower.
*----------------------------------------------------------------------
SetPartCopper:
	bsr.w	WaitVblank
	move.w	d0,PartCopL
	swap	d0
	move.w	d0,PartCopH
	rts

*----------------------------------------------------------------------
* Turn the 14 lines of each of the four dissolve masks into 4 interleaved
* bitplanes by repeating every word four times, working backwards in place.
*----------------------------------------------------------------------
ExpandMasks:
	lea	DissolveMasksEnd,a0
	lea	CopOpening,a1
	moveq	#55,d0
.loop
	move.w	-(a0),-(a1)
	move.w	(a0),-(a1)
	move.w	(a0),-(a1)
	move.w	(a0),-(a1)
	dbf	d0,.loop

*----------------------------------------------------------------------
* Clear the text screen (falls through from ExpandMasks).
*----------------------------------------------------------------------
ClearTextScreen:
	lea	ChipScreen,a0
	move.w	#5631,d0
.loop
	clr.l	(a0)+
	dbf	d0,.loop
	rts

*----------------------------------------------------------------------
* Text printer, one step per frame.  Steps 0-3 blit the current character
* through mask 0-3 (D = A AND B); the next call fetches a new character.
*----------------------------------------------------------------------
PrintStep:
	addi.w	#112,DissolveStep		; next mask (14 lines x 4 planes x 2 bytes)
	cmpi.w	#448,DissolveStep
	bcc.w	.next
	lea	DissolveMasks,a0
	add.w	DissolveStep(pc),a0		; mask for this step
	WAITBLIT
	move.l	a0,BLTBPTH(a6)			; B = mask
	move.l	TextGlyphPtr(pc),BLTAPTH(a6)	; A = character
	move.l	TextDest(pc),BLTDPTH(a6)	; D = screen
	move.w	#$ffff,BLTAFWM(a6)
	move.l	#$dc00000,BLTCON0(a6)		; D = A AND B
	clr.w	BLTBMOD(a6)
	move.l	#$26002a,BLTAMOD(a6)
	move.w	#$e01,BLTSIZE(a6)		; 56 lines x 1 words
	rts

.next:
	move.w	#-112,DissolveStep
	move.l	TextPtr(pc),a0
	moveq	#0,d0
	move.b	(a0)+,d0			; next character
	bpl.w	.skip4
; $ff: new line
	addq.b	#1,d0
	bne.s	.skip
	move.l	a0,TextPtr			; 15 lines x 4 planes x 44 bytes
	addi.l	#2640,TextLineDest
	move.l	TextLineDest(pc),TextDest
	bra.w	.next
; $fe: end of page, $00: end of all pages
.skip
	addq.b	#1,d0
	bne.s	.skip2
	move.l	a0,TextPtr
	bra.s	.skip3
.skip2
	move.l	#TextPages,TextPtr
.skip3
	st	TextPageDone
	move.l	#ChipScreen,d0
	move.l	d0,TextDest
	move.l	d0,TextLineDest
	rts
.skip4
	move.l	a0,TextPtr
	addq.l	#2,TextDest
	beq.w	.next				; never true, harmless
	lea	TextGlyphs-$40(pc),a0
	add.w	d0,d0
	lea	TextFont,a1
	add.w	0(a0,d0.w),a1
	move.l	a1,TextGlyphPtr
	rts
TextPageDone:
	dc.w	$0000
TextGlyphPtr:					; graphics of the current character
	dc.l	$00000000
TextDest:					; its position on the screen
	dc.l	$00070000
TextLineDest:					; start of the current line
	dc.l	$00070000
DissolveStep:					; 0,$70,$e0,$150 = offset of the mask
	dc.w	$01c0
TextPtr:					; next character of the text pages
	dc.l	TextPages
WipeDone:
	dc.w	$0000

InitWipe:
	move.w	#$2b50,WipeUpOfs
	move.w	#$2c00,WipeDownOfs		; from the middle of the screen
	clr.w	WipeDone
	rts

*----------------------------------------------------------------------
* Clear two lines (4 planes) per frame, starting from the middle and moving
* to the top and the bottom.
*----------------------------------------------------------------------
WipeStep:
	lea	ChipScreen,a0
	add.w	WipeUpOfs(pc),a0
	moveq	#43,d0
.loop
	clr.l	(a0)+
	dbf	d0,.loop
	lea	ChipScreen,a0
	add.w	WipeDownOfs(pc),a0
	moveq	#43,d0
.loop2
	clr.l	(a0)+
	dbf	d0,.loop2
	addi.w	#176,WipeDownOfs
	subi.w	#176,WipeUpOfs
	bpl.s	.skip
	st	WipeDone
.skip
	rts
WipeUpOfs:
	dc.w	$0000
WipeDownOfs:
	dc.w	$5750
ColourPause:					; frames until the next bubble colour fade
	dc.w	$0000
ColourSteps:					; remaining steps of the fade
	dc.w	$0010
ColourToggle:					; one step every second frame
	dc.w	$0000

*----------------------------------------------------------------------
* Fade the bubble sprites from one palette to the next.  The colours of the
* four layers sit in the main copper list.
*----------------------------------------------------------------------
CycleBubbleColours:
	tst.w	ColourPause
	beq.s	.skip
	subq.w	#1,ColourPause
	rts
.skip
	tst.w	ColourSteps
	beq.s	.skip3
	eori.b	#1,ColourToggle
	beq.s	.skip2
	bsr.w	FadeStep
	subq.w	#1,ColourSteps
.skip2
	rts
.skip3
	move.w	#16,ColourSteps
	addq.l	#6,FadeTarget
	addi.l	#12,FadeCopper
	cmpi.l	#UpperBar,FadeCopper
	bcs.s	.skip5
	move.w	#50,ColourPause
	move.l	#BubbleColours,FadeCopper
.loop
	lea	BubblePalettes(pc),a0
	add.w	BubblePalIndex(pc),a0
	move.l	(a0),d0
	bpl.s	.skip4
	clr.w	BubblePalIndex
	bra.s	.loop
.skip4
	move.l	d0,FadeTarget
	addq.w	#4,BubblePalIndex
	rts
.skip5
	rts

*----------------------------------------------------------------------
* Move FadeCount+1 colours of a copper list one step towards a palette.
* Red, green and blue are each incremented or decremented by one, so any
* palette reaches any other after at most 15 calls.
*----------------------------------------------------------------------
FadeStep:
	move.l	FadeTarget(pc),a0
	move.l	FadeCopper(pc),a1
	addq.l	#2,a1				; first value word
	move.w	FadeCount(pc),d2
.loop
	move.w	(a0)+,d0			; wanted colour
	move.w	(a1),d1				; current colour
	moveq	#1,d5
	movem.w	d0-d1,-(sp)
; blue
	andi.w	#$f,d0
	andi.w	#$f,d1
	cmp.w	d0,d1
	beq.s	.skip2
	bcs.s	.skip
	sub.w	d5,(a1)
	bra.s	.skip2
.skip
	add.w	d5,(a1)
.skip2
	lsl.w	#4,d5
	movem.w	(sp),d0-d1
; green
	andi.w	#$f0,d0
	andi.w	#$f0,d1
	cmp.w	d0,d1
	beq.s	.skip4
	bcs.s	.skip3
	sub.w	d5,(a1)
	bra.s	.skip4
.skip3
	add.w	d5,(a1)
.skip4
	lsl.w	#4,d5
	movem.w	(sp)+,d0-d1
; red
	andi.w	#$f00,d0
	andi.w	#$f00,d1
	cmp.w	d0,d1
	beq.s	.skip6
	bcs.s	.skip5
	sub.w	d5,(a1)
	bra.s	.skip6
.skip5
	add.w	d5,(a1)
.skip6
	addq.l	#4,a1				; next MOVE of the copper list
	dbf	d2,.loop
	rts
FadeCopper:					; copper list with the colours
	dc.l	BubbleColours
FadeTarget:					; palette to reach
	dc.l	BubbleBlue
FadeCount:					; number of colours - 1
	dc.w	$0002
BlackPalette:
	ds.w	32
BubblePalIndex:
	dc.w	$0000
BubblePalettes:					; terminated by -1
	dc.l	BubbleBlue
	dc.l	BubbleYellow
	dc.l	BubbleRed
	dc.l	BubbleGreen
	dc.l	BubbleGold
	dc.l	BubbleDeepBlue
	dc.l	BubbleGrey
	dc.l	$ffffffff

*----------------------------------------------------------------------
* Three colours for each of the four bubble sizes
*----------------------------------------------------------------------
BubbleBlue:
	dc.w	$0799,$0367,$0344
	dc.w	$08bb,$0368,$0233
	dc.w	$0add,$0467,$0233
	dc.w	$0cff,$0589,$0355
BubbleYellow:
	dc.w	$0790,$0360,$0340
	dc.w	$08b0,$0360,$0230
	dc.w	$0ad0,$0460,$0230
	dc.w	$0cf0,$0580,$0350
BubbleRed:
	dc.w	$0920,$0730,$0430
	dc.w	$0b20,$0820,$0430
	dc.w	$0d20,$0610,$0430
	dc.w	$0f20,$0810,$0510
BubbleGreen:
	dc.w	$0090,$0070,$0040
	dc.w	$00b0,$0080,$0040
	dc.w	$00d0,$0060,$0040
	dc.w	$00f0,$0080,$0050
BubbleGold:
	dc.w	$0909,$0606,$0404
	dc.w	$0b0b,$0808,$0404
	dc.w	$0d0d,$0606,$0303
	dc.w	$0f0f,$0808,$0505
BubbleDeepBlue:
	dc.w	$0029,$0027,$0025
	dc.w	$002b,$0028,$0023
	dc.w	$003d,$0036,$0033
	dc.w	$004f,$0038,$0025
BubbleGrey:
	dc.w	$0997,$0664,$0332
	dc.w	$0bb9,$0886,$0332
	dc.w	$0ddb,$0664,$0331
	dc.w	$0ffd,$0886,$0553
