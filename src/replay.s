*----------------------------------------------------------------------
* src/replay.s - music replay routine (3 byte per note format)
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Compute the start of every sample and switch the audio filter off.
*----------------------------------------------------------------------
MusicInit:
	move.l	ModulePtr(pc),a0		; module
	lea	$43c(a0),a1			; patterns
	lea	$3b8(a0),a3			; position list
; highest pattern number -> start of the samples
	moveq	#0,d0
	moveq	#127,d1
.loop
	cmp.b	(a3)+,d0
	bcc.s	.skip
	move.b	-1(a3),d0
.skip
	dbf	d1,.loop
	addq.b	#1,d0
	mulu.w	#768,d0				; 64 rows x 4 channels x 3 bytes
	add.l	d0,a1
	lea	$2a(a0),a3			; instrument headers
	lea	SampleStarts(pc),a2
	moveq	#30,d0
.loop2
	clr.w	(a1)				; silence the first two bytes
	move.l	a1,(a2)+
	moveq	#0,d1
	move.w	(a3),d1
	add.l	d1,d1
	add.l	d1,a1
	lea	$1e(a3),a3
	dbf	d0,.loop2
	move.b	$3b6(a0),SongLengthL		; song length
	move.b	$3b7(a0),SongRestartL		; restart position
	move.b	CIAAPRA,d0
	andi.b	#2,d0
	move.b	d0,FilterState
	bset.b	#1,CIAAPRA			; power LED off = filter off
	rts

MusicStop:
	move.b	FilterState(pc),d0
	andi.b	#$fd,CIAAPRA
	or.b	d0,CIAAPRA
	move.w	#$f,DMACON(a6)			; disable AUD0+AUD1+AUD2+AUD3
	clr.w	AUD0VOL(a6)
	clr.w	AUD1VOL(a6)
	clr.w	AUD2VOL(a6)
	clr.w	AUD3VOL(a6)
	rts

*----------------------------------------------------------------------
* Called once per frame.
*----------------------------------------------------------------------
MusicPlay:
	subq.w	#1,TickCounter
	ble.s	.newrow
; between two rows: run the effects only
	lea	Channel0(pc),a4
	lea	AUD0LCH(a6),a5
	bsr.w	ChannelEffects
	lea	Channel1(pc),a4
	lea	AUD1LCH(a6),a5
	bsr.w	ChannelEffects
	lea	Channel2(pc),a4
	lea	AUD2LCH(a6),a5
	bsr.w	ChannelEffects
	lea	Channel3(pc),a4
	lea	AUD3LCH(a6),a5
	bsr.w	ChannelEffects
	bra.w	.checkbreak

.newrow:
	move.l	ModulePtr(pc),a0
	lea	$c(a0),a3
	lea	$3b8(a0),a2
	lea	$43c(a0),a0
	moveq	#0,d1
	move.w	SongPos(pc),d0
	move.b	0(a2,d0.w),d1			; pattern number
	mulu.w	#768,d1				; its offset
	add.w	RowOffset(pc),d1
	clr.w	DmaMask
	lea	AUD0LCH(a6),a5
	lea	Channel0(pc),a4
	bsr.w	PlayNote
	addq.w	#3,d1
	lea	$10(a5),a5
	lea	Channel1(pc),a4
	bsr.w	PlayNote
	addq.w	#3,d1
	lea	$10(a5),a5
	lea	Channel2(pc),a4
	bsr.w	PlayNote
	addq.w	#3,d1
	lea	$10(a5),a5
	lea	Channel3(pc),a4
	bsr.w	PlayNote
; start the samples of all the channels that got a new note
	move.w	DmaMask(pc),d0
	beq.s	.skip
	move.w	#239,d1
.loop
	dbf	d1,.loop			; wait for the audio DMA to notice the stop
	ori.w	#$8000,d0
	move.w	d0,DMACON(a6)
	move.w	#239,d1
.loop2
	dbf	d1,.loop2			; wait again before writing the loop pointers
.skip
	bsr.w	SetLoops
	move.w	Speed(pc),TickCounter
	addi.w	#12,RowOffset			; 4 notes of 3 bytes
	cmpi.w	#$300,RowOffset
	blt.s	.checkbreak

.nextpattern:
	clr.b	BreakFlag
	clr.w	RowOffset
	addq.w	#1,SongPos
	andi.w	#$7f,SongPos
	move.w	SongPos(pc),d0
	cmp.w	SongLength(pc),d0
	bne.s	.checkbreak
	move.w	SongRestart(pc),SongPos

.checkbreak:
	tst.b	BreakFlag
	bne.s	.nextpattern
	rts

*----------------------------------------------------------------------
* Audio hardware latches its pointers when a sample starts, so the loop can be
* set immediately afterwards.
*----------------------------------------------------------------------
SetLoops:
	lea	Channel0(pc),a4
	move.l	$a(a4),AUD0LCH(a6)
	move.w	$e(a4),AUD0LEN(a6)
	move.l	$28(a4),AUD1LCH(a6)
	move.w	$2c(a4),AUD1LEN(a6)
	move.l	$46(a4),AUD2LCH(a6)
	move.w	$4a(a4),AUD2LEN(a6)
	move.l	$64(a4),AUD3LCH(a6)
	move.w	$68(a4),AUD3LEN(a6)
	rts
SampleOffsets:					; instrument number * 30
	dc.w	$0000,$001e,$003c,$005a,$0078,$0096,$00b4,$00d2
	dc.w	$00f0,$010e,$012c,$014a,$0168,$0186,$01a4,$01c2
	dc.w	$01e0,$01fe,$021c,$023a,$0258,$0276,$0294,$02b2
	dc.w	$02d0,$02ee,$030c,$032a,$0348,$0366,$0384,$03a2

*----------------------------------------------------------------------
* Unpack a note:  byte 0 = ssnnnnnn  byte 1 = sssscccc  byte 2 = parameter
* (s instrument, n note number 1-36, c effect command).
*----------------------------------------------------------------------
PlayNote:
	move.b	0(a0,d1.w),(a4)
	move.b	1(a0,d1.w),n_cmd(a4)
	move.b	2(a0,d1.w),n_param(a4)
	moveq	#0,d2				; instrument number
	move.b	n_cmd(a4),d2
	lsr.b	#4,d2
	move.b	(a4),d0
	lsr.b	#6,d0
	lsl.b	#4,d0
	or.b	d0,d2
	beq.w	.skip				; none: keep the old one
	lea	SampleStarts-4(pc),a1
	add.w	d2,d2
	move.w	d2,d0
	add.w	d2,d2
	move.l	0(a1,d2.l),n_start(a4)
	lea	SampleOffsets(pc),a1
	move.w	0(a1,d0.w),d2
	move.w	0(a3,d2.w),n_length(a4)
	move.w	2(a3,d2.w),n_finetune(a4)	; finetune and volume
	move.w	-2(a3,d2.w),n_transpose(a4)	; private use of the last bytes of the name
	moveq	#0,d3
	move.w	4(a3,d2.w),d3			; loop start
	move.l	n_start(a4),d0
	add.w	d3,d3
	add.l	d3,d0
	move.l	d0,n_loopstart(a4)
	move.w	6(a3,d2.w),n_replen(a4)
	clr.w	d0
	move.b	n_volume(a4),d0
	move.w	d0,AUD_VOL(a5)
.skip
	move.b	(a4),d0
	andi.b	#$3f,d0
	beq.w	RowEffects			; no note
	move.b	(a4),n_lastnote(a4)
	tst.w	n_length(a4)
	beq.w	StopAndEffects
	tst.b	n_finetune(a4)
	bne.w	StopAndEffects
; effects 3 and 5 slide to the note instead of playing it
	move.b	n_cmd(a4),d0
	andi.b	#$f,d0
	cmpi.b	#5,d0
	beq.w	SetPortamento
	cmpi.b	#3,d0
	beq.w	SetPortamento
	lea	PeriodTable(pc),a1
	move.b	(a4),d0
	andi.w	#$3f,d0
	add.w	d0,d0
	move.w	0(a1,d0.w),d0
	add.w	n_transpose(a4),d0
	move.w	d0,n_period(a4)
	move.w	n_dmabit(a4),DMACON(a6)		; stop the channel
	clr.b	n_vibpos(a4)
	move.l	n_start(a4),(a5)		; AUDxLC
	move.w	n_length(a4),AUD_LEN(a5)	; AUDxLEN
	move.w	n_period(a4),AUD_PER(a5)
	move.w	n_dmabit(a4),d0
	or.w	d0,DmaMask
; effects executed with the note
	move.b	n_cmd(a4),d0
	andi.b	#$f,d0
	cmpi.b	#12,d0
	beq.w	SetVolume
	cmpi.b	#14,d0
	beq.w	ExtendedCmd
	cmpi.b	#13,d0
	beq.w	PatternBreak
	cmpi.b	#11,d0
	beq.w	PositionJump
	cmpi.b	#15,d0
	beq.w	SetSpeed
	rts

SetPortamento:
	move.b	(a4),d2
	andi.w	#$3f,d2
	add.w	d2,d2
	lea	PeriodTable(pc),a1
	move.w	0(a1,d2.w),d2
	move.w	d2,n_wantedperiod(a4)		; period to reach
	move.w	n_period(a4),d0
	clr.b	n_portadir(a4)
	cmp.w	d0,d2
	beq.s	.same
	bgt.w	RowEffects
	addq.b	#1,n_portadir(a4)
	bra.w	RowEffects

.same:
	clr.w	n_wantedperiod(a4)
	rts

*----------------------------------------------------------------------
* Effect 3: tone portamento
*----------------------------------------------------------------------
TonePorta:
	move.b	n_param(a4),d0
	beq.s	TonePortaGo
	move.b	d0,n_portaspeed(a4)
	clr.b	n_param(a4)

TonePortaGo:
	tst.w	n_wantedperiod(a4)
	beq.s	ReplayRts
	moveq	#0,d0
	move.b	n_portaspeed(a4),d0
	tst.b	n_portadir(a4)
	bne.s	TonePortaUp
	add.w	d0,n_period(a4)
	move.w	n_wantedperiod(a4),d0
	cmp.w	n_period(a4),d0
	bgt.s	PutPeriod
	move.w	n_wantedperiod(a4),n_period(a4)
	clr.w	n_wantedperiod(a4)

PutPeriod:
	move.w	n_period(a4),AUD_PER(a5)

ReplayRts:
	rts

TonePortaUp:
	sub.w	d0,n_period(a4)
	move.w	n_wantedperiod(a4),d0
	cmp.w	n_period(a4),d0
	blt.s	PutPeriod
	move.w	n_wantedperiod(a4),n_period(a4)
	clr.w	n_wantedperiod(a4)
	move.w	n_period(a4),AUD_PER(a5)
	rts
VibratoTable:
	dc.b	$00,$18,$31,$4a,$61,$78,$8d,$a1,$b4,$c5,$d4,$e0,$eb,$f4,$fa,$fd
	dc.b	$ff,$fd,$fa,$f4,$eb,$e0,$d4,$c5,$b4,$a1,$8d,$78,$61,$4a,$31,$18

*----------------------------------------------------------------------
* Effect 4: vibrato
*----------------------------------------------------------------------
Vibrato:
	move.b	n_param(a4),d0
	beq.s	VibratoGo
	move.b	d0,d1
	andi.b	#$f,d1
	beq.w	VibSetDepth
	move.b	d0,d1
	andi.b	#$f0,d1
	beq.w	VibSetSpeed
	move.b	d0,n_vibcmd(a4)

VibratoGo:
	move.b	n_vibpos(a4),d0
	lsr.w	#2,d0
	andi.w	#$1f,d0
	moveq	#0,d2
	move.b	VibratoTable(pc,d0.w),d2
	move.b	n_vibcmd(a4),d0
	andi.w	#$f,d0
	mulu.w	d0,d2
	lsr.w	#7,d2
	move.w	n_period(a4),d0
	tst.b	n_vibpos(a4)
	bmi.s	.skip
	add.w	d2,d0
	bra.s	.skip2
.skip
	sub.w	d2,d0
.skip2
	move.w	d0,AUD_PER(a5)
	move.b	n_vibcmd(a4),d0
	lsr.w	#2,d0
	andi.w	#$3c,d0
	add.b	d0,n_vibpos(a4)
	rts

VibSetDepth:
	andi.b	#$f,n_vibcmd(a4)
	or.b	d0,n_vibcmd(a4)
	bra.w	VibratoGo

VibSetSpeed:
	andi.b	#$f0,n_vibcmd(a4)
	or.b	d0,n_vibcmd(a4)
	bra.w	VibratoGo
ArpeggioTable:					; phase of the arpeggio for each tick
	dc.b	$00,$01,$02,$00,$01,$02,$00,$01,$02,$00,$01,$02,$00,$01,$02,$00
	dc.b	$01,$02,$00,$01,$02,$00,$01,$02,$00,$01,$02,$00,$01,$02,$00,$01

*----------------------------------------------------------------------
* Effect 0: arpeggio.  (The period is added to the note index in front of the
* table lookup, which cannot be right; the song does not use this effect.)
*----------------------------------------------------------------------
Arpeggio:
	move.w	TickCounter(pc),d0
	move.b	ArpeggioTable(pc,d0.w),d0
	beq.s	.base
	cmpi.b	#2,d0
	beq.s	.skip
	moveq	#0,d0
	move.b	n_param(a4),d0
	lsr.b	#4,d0
	bra.s	.skip2
.skip
	moveq	#0,d0
	move.b	n_param(a4),d0
	andi.b	#$f,d0
.skip2
	move.b	n_lastnote(a4),d2
	andi.w	#$3f,d2
	lea	PeriodTable(pc),a1
	add.w	d0,d2
	add.w	n_transpose(a4),d2
	add.w	n_period(a4),d2
	add.w	d2,d2
	move.w	0(a1,d2.w),AUD_PER(a5)
	rts

.base:
	move.w	n_period(a4),AUD_PER(a5)
	rts

ResetPeriod:
	move.w	n_period(a4),AUD_PER(a5)
	rts

*----------------------------------------------------------------------
* Effects executed between the rows
*----------------------------------------------------------------------
ChannelEffects:
	move.b	n_cmd(a4),d0
	lsl.w	#8,d0
	add.b	n_param(a4),d0
	andi.w	#$fff,d0
	beq.s	ResetPeriod
	move.b	n_cmd(a4),d0
	andi.b	#$f,d0
	beq.s	Arpeggio
	cmpi.b	#1,d0
	beq.s	SlideUp
	cmpi.b	#2,d0
	beq.s	SlideDown
	cmpi.b	#3,d0
	beq.w	TonePorta
	cmpi.b	#4,d0
	beq.w	Vibrato
	cmpi.b	#5,d0
	beq.s	PortaVolSlide
	cmpi.b	#6,d0
	beq.s	VibratoVolSlide
	move.w	n_period(a4),AUD_PER(a5)
	cmpi.b	#10,d0
	beq.s	VolumeSlide
	cmpi.b	#14,d0
	beq.w	ExtendedIfRetrig
	rts

SlideUp:
	moveq	#0,d0
	move.b	n_param(a4),d0
	sub.w	d0,n_period(a4)
	move.w	n_period(a4),d0
	cmpi.w	#113,d0				; highest note
	bpl.s	.skip
	move.w	#113,n_period(a4)
.skip
	move.w	n_period(a4),AUD_PER(a5)
	rts

SlideDown:
	moveq	#0,d0
	move.b	n_param(a4),d0
	add.w	d0,n_period(a4)
	move.w	n_period(a4),d0
	cmpi.w	#856,d0				; lowest note
	bmi.s	.skip
	move.w	#856,n_period(a4)
.skip
	move.w	n_period(a4),AUD_PER(a5)
	rts

VibratoVolSlide:
	bsr.w	VibratoGo
	bra.s	VolumeSlide

PortaVolSlide:
	bsr.w	TonePortaGo

VolumeSlide:
	moveq	#0,d0
	move.b	n_param(a4),d0
	lsr.b	#4,d0
	beq.s	.down
	add.b	d0,n_volume(a4)
	cmpi.b	#64,n_volume(a4)
	bmi.s	.skip
	move.b	#64,n_volume(a4)
.skip
	moveq	#0,d0
	move.b	n_volume(a4),d0
	move.w	d0,AUD_VOL(a5)
	rts

.down:
	move.b	n_param(a4),d0
	andi.b	#$f,d0
	sub.b	d0,n_volume(a4)
	bpl.s	.skip2
	clr.b	n_volume(a4)
.skip2
	moveq	#0,d0
	move.b	n_volume(a4),d0
	move.w	d0,AUD_VOL(a5)
	rts

StopAndEffects:
	move.w	n_dmabit(a4),CUSTOM+DMACON

RowEffects:
	move.b	n_cmd(a4),d0
	andi.b	#$f,d0
	beq.w	ReplayRts
	cmpi.b	#14,d0
	beq.s	ExtendedCmd
	cmpi.b	#13,d0
	beq.w	PatternBreak
	cmpi.b	#11,d0
	beq.w	PositionJump
	cmpi.b	#12,d0
	beq.w	SetVolume
	cmpi.b	#15,d0
	beq.w	SetSpeed
	rts

ExtendedIfRetrig:
	move.b	n_param(a4),d0
	andi.b	#$f0,d0
	cmpi.b	#-32,d0
	beq.w	ReplayRts

ExtendedCmd:
	move.b	n_param(a4),d0
	move.b	d0,d2
	lsr.b	#4,d2
	cmpi.b	#9,d2				; E9x: retrigger
	beq.w	.retrig
	cmpi.b	#14,d2				; EEx: pattern delay
	beq.w	.delay
; E0x: audio filter
	andi.b	#1,d0
	add.b	d0,d0
	andi.b	#$fd,CIAAPRA
	or.b	d0,CIAAPRA
	rts

.retrig:
	move.l	d1,-(sp)
	moveq	#0,d0
	move.b	n_param(a4),d0
	andi.b	#$f,d0
	beq.w	.skip2
	moveq	#0,d1
	move.w	TickCounter(pc),d1
	bne.w	.skip
	move.b	(a4),d1
	andi.w	#$3f,d1
	bne.w	.skip2
	moveq	#0,d1
	move.w	TickCounter(pc),d1
.skip
	divu.w	d0,d1
	swap	d1
	tst.w	d1
	bne.w	.skip2
	move.w	n_dmabit(a4),DMACON(a6)
	move.w	#239,d0
.loop
	dbf	d0,.loop
	move.l	n_start(a4),(a5)
	move.w	n_length(a4),AUD_LEN(a5)
	move.w	n_dmabit(a4),d0
	bset.l	#15,d0
	move.w	d0,DMACON(a6)
	move.w	#239,d0
.loop2
	dbf	d0,.loop2
	move.l	n_loopstart(a4),(a5)
	move.l	n_replen(a4),AUD_LEN(a5)
.skip2
	move.l	(sp)+,d1
	rts

.delay:
	andi.w	#$f,d0
	move.w	Speed(pc),d2
	muls.w	d0,d2
	move.w	d2,TickCounter
	rts

PositionJump:
	move.b	n_param(a4),d0
	subq.b	#1,d0
	move.b	d0,SongPosL

PatternBreak:
	move.b	#1,BreakFlag
	rts

SetVolume:
	cmpi.b	#64,n_param(a4)
	bls.s	.skip
	move.b	#64,n_param(a4)
.skip
	moveq	#0,d0
	move.b	n_param(a4),d0
	move.b	d0,n_volume(a4)
	move.w	d0,AUD_VOL(a5)
	rts

SetSpeed:
	moveq	#0,d0
	move.b	n_param(a4),d0
	bne.s	.skip
	addq.b	#1,d0
	bra.s	.skip2
.skip
	cmpi.b	#31,d0
	bls.s	.skip2
	moveq	#31,d0
.skip2
	move.w	d0,Speed
	rts
