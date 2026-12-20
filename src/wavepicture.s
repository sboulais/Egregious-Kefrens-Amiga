*----------------------------------------------------------------------
* src/wavepicture.s - the title picture on a sine wave
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Every pixel of the 224x234 picture is moved by the CPU.
*----------------------------------------------------------------------
ShowWavePicture:
	WAITBLIT
	bsr.w	WaitVblank
	move.l	#CopWavePicture,d0
	bsr.w	SetPartCopper
	bsr.w	DrawWavePicture
; second time: double the frequency of the wave
	lea	PictureWave,a0
	move.l	a0,a1
	move.l	a0,a2
	moveq	#127,d1
.loop
	move.w	(a1),d0
	move.w	d0,(a0)+
	addq.w	#4,a1
	dbf	d1,.loop
	lea	$100(a2),a0
	moveq	#127,d1
.loop2
	move.w	(a2)+,(a0)+
	dbf	d1,.loop2
	bsr.w	DrawWavePicture			; draw again
	move.w	#50,Timer
.loop3
	bsr.w	WaitVblank
	subq.w	#1,Timer
	bne.s	.loop3
	rts

DrawWavePicture:
	lea	ChipScreen,a0
	move.l	a0,d0
	addi.l	#$6720,d0
.loop
	clr.l	(a0)+
	cmp.l	d0,a0
	bcs.s	.loop
	move.l	#WaveColours,FadeCopper
	move.l	#TitlePalette,FadeTarget
	move.w	#30,FadeCount
; fade in
	move.w	#16,Timer
.loop2
	bsr.w	WaitVblank
	bsr.w	FadeStep
	subq.w	#1,Timer
	bne.s	.loop2
	lea	TitlePicture,a0			; picture, 28 bytes x 5 planes per line
	lea	PictureWave,a2			; one wave value for each column
	lea	ChipScreen,a1
	move.w	#233,d6
	move.w	#490,d2				; distance of the first line

.line:
	move.w	#-448,d3
	move.l	a2,a3
	moveq	#27,d7
.loop3
	moveq	#7,d0

.pixel:
	move.w	(a3)+,d1			; height of the wave
; colour 0 is skipped
	btst.b	d0,(a0)
	bne.s	.skip
	btst.b	d0,$1c(a0)
	bne.s	.skip
	btst.b	d0,$38(a0)
	bne.s	.skip
	btst.b	d0,$54(a0)
	bne.s	.skip
	btst.b	d0,$70(a0)
	beq.s	.next
; perspective projection of the pixel
.skip
	ext.l	d1
	move.w	d3,d4
	ext.l	d4
	asl.l	#5,d1
	asl.l	#6,d4
	divs.w	d2,d1
	divs.w	d2,d4
	subi.w	#136,d1
	addi.w	#160,d4
	mulu.w	#200,d1				; 5 x 40 bytes per line
	cmpi.w	#$6658,d1
	bhi.s	.next
	move.b	d4,d5
	lsr.w	#3,d4
	add.w	d4,d1
	not.b	d5
; write all five planes, so nearer pixels hide the others
	btst.b	d0,(a0)
	beq.s	.skip2
	bset.b	d5,0(a1,d1.l)
	bra.s	.skip3
.skip2
	bclr.b	d5,0(a1,d1.l)
.skip3
	btst.b	d0,$1c(a0)
	beq.s	.skip4
	bset.b	d5,$28(a1,d1.l)
	bra.s	.skip5
.skip4
	bclr.b	d5,$28(a1,d1.l)
.skip5
	btst.b	d0,$38(a0)
	beq.s	.skip6
	bset.b	d5,$50(a1,d1.l)
	bra.s	.skip7
.skip6
	bclr.b	d5,$50(a1,d1.l)
.skip7
	btst.b	d0,$54(a0)
	beq.s	.skip8
	bset.b	d5,$78(a1,d1.l)
	bra.s	.skip9
.skip8
	bclr.b	d5,$78(a1,d1.l)
.skip9
	addi.w	#40,d1
	btst.b	d0,$70(a0)
	beq.s	.skip10
	bset.b	d5,$78(a1,d1.l)
	bra.s	.next
.skip10
	bclr.b	d5,$78(a1,d1.l)

.next:
	addq.w	#4,d3
	dbf	d0,.pixel
	addq.l	#1,a0
	dbf	d7,.loop3
	add.w	#112,a0
	subq.w	#1,d2
	dbf	d6,.line
; fade out
	move.l	#WaveColours,FadeCopper
	move.l	#BlackPalette,FadeTarget
	move.w	#30,FadeCount
	move.w	#100,Timer
.loop4
	bsr.w	WaitVblank
	bsr.w	WaitVblank
	cmpi.w	#16,Timer
	bgt.s	.skip11
	bsr.w	FadeStep
.skip11
	subq.w	#1,Timer
	bne.s	.loop4
	rts
