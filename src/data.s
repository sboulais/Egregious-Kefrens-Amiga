*----------------------------------------------------------------------
* src/data.s - objects, main copper lists, texts and tables
*----------------------------------------------------------------------

	include	"data/objects/cube.s"

	include	"copper/title.s"
TitlePalette:
	dc.w	$0eee,$0ded,$0cdc,$0bcb,$0aba,$09a9,$0898,$0787
	dc.w	$0676,$0565,$0454,$0343,$0232,$0121,$0010,$0600
	dc.w	$0007,$0f33,$0c00,$0900,$033f,$000d,$000a,$0fe9
	dc.w	$0db6,$0c84,$0b73,$0a62,$0941,$0731,$0521

	include	"copper/main.s"

	include	"data/objects/pyramid.s"
PyrPalette:
	dc.w	$0000,$0fff,$0ddd,$0bbb,$0f0f,$0dad,$0b8b,$0969
	dc.w	$0d0d,$0b8b,$0969,$0747,$0b0b,$0969,$0747,$0525
	ds.w	4
PyrAngleY:
	dc.w	$0000
ObjAngleY:
	dc.w	$0000
PyrAngleZ:
	dc.w	$0438
ObjAngleZ:
	dc.w	$0438
PyrAngleX:
	dc.w	$0000
ObjAngleX:
	dc.w	$0000
	dc.l	0
PyrDistance:
	dc.w	$38a4
	dc.w	0
PyrFacesPtr:
	dc.l	PyrFaces
PyrCornersPtr:
	dc.l	PyrCorners
BobX:						; ten longwords
	dc.l	$000000a0
	dc.l	$000000a0
	dc.l	$000000a0
	dc.l	$000000a0
	dc.l	$000000a0
	dc.l	$000000a0
	dc.l	$000000a0
	dc.l	$000000a0
	dc.l	$000000a0
	dc.l	$000000a0
BobY:
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
BobPhases:					; position of each bob on BobPath: x, then y
	dc.w	$0000,$00a0,$0140,$01e0,$0280,$02bc,$0064,$01f4,$0384,$0050
	dc.w	$0000,$00a0,$0140,$01e0,$0280,$02bc,$00c8,$01f4,$0384,$0050
BobSpeeds:
	dc.w	$001c,$0014,$0020,$001e,$001c,$001e,$0020,$0014,$001c,$001e
	dc.w	$0020,$001e,$001c,$001e,$0020,$001e,$001c,$0014,$0020,$0014
BobSpeedOfs:
	dc.w	0
PyrFrame:
	dc.w	0

	include	"copper/pyramids.s"

	include	"data/objects/credits.s"

	include	"data/texts/pages.s"
TextGlyphs:					; offset in TextFont of the characters from ' ' to 'Z'
	dc.w	$0986,$0982,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0984,$0980,$0000
	dc.w	$001c,$096c,$096e,$0970,$0972,$0974,$0976,$0978
	dc.w	$097a,$097c,$097e,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0002,$0004,$0006,$0008,$000a,$000c
	dc.w	$000e,$0010,$0012,$0014,$0016,$0018,$001a,$001c
	dc.w	$001e,$0020,$0022,$0024,$0026,$0960,$0962,$0964
	dc.w	$0966,$0968,$096a

	include	"data/texts/scroller.s"
ScrollCount:					; pixels until the next character
	dc.w	$0000
ScrollGlyphs:					; offset in ScrollFont, ' ' to 'Z'
	dc.w	$13d4,$13d4,$13d4,$13d4,$13d4,$13d4,$13d4,$13d4
	dc.w	$13d4,$13d4,$13d4,$13d4,$13d4,$13cc,$13c8,$13d4
	dc.w	$13d4,$13d4,$13d4,$13d4,$13d4,$13d4,$13d4,$13d4
	dc.w	$13d4,$13d4,$13d0,$13d4,$13d4,$13d4,$13d4,$13d4
	dc.w	$13d4,$0000,$0004,$0008,$000c,$0010,$0014,$0018
	dc.w	$001c,$0020,$0024,$09d8,$09dc,$09e0,$09e4,$09e8
	dc.w	$09ec,$09f0,$09f4,$09f8,$09fc,$13b0,$13b4,$13b8
	dc.w	$13bc,$13c0,$13c4
GreetSine:					; 180 degrees, amplitude 30000
	dc.w	$0000,$0170,$02e0,$0450,$05c0,$072f,$089e,$0a0d
	dc.w	$0b7c,$0cea,$0e58,$0fc5,$1131,$129d,$1408,$1573
	dc.w	$16dc,$1845,$19ad,$1b13,$1c79,$1ddd,$1f41,$20a3
	dc.w	$2204,$2364,$24c2,$261f,$277a,$28d4,$2a2c,$2b83
	dc.w	$2cd8,$2e2b,$2f7d,$30cc,$321a,$3366,$34b0,$35f8
	dc.w	$373d,$3881,$39c2,$3b02,$3c3f,$3d79,$3eb1,$3fe7
	dc.w	$411b,$424b,$437a,$44a5,$45ce,$46f5,$4818,$4939
	dc.w	$4a57,$4b72,$4c8b,$4da0,$4eb2,$4fc2,$50ce,$51d7
	dc.w	$52dd,$53df,$54df,$55db,$56d4,$57ca,$58bc,$59ab
	dc.w	$5a96,$5b7e,$5c62,$5d43,$5e20,$5ef9,$5fcf,$60a1
	dc.w	$6170,$623a,$6301,$63c4,$6483,$653f,$65f6,$66aa
	dc.w	$6759,$6805,$68ac,$6950,$69ef,$6a8b,$6b22,$6bb5
	dc.w	$6c44,$6ccf,$6d55,$6dd8,$6e56,$6ed0,$6f45,$6fb7
	dc.w	$7024,$708c,$70f1,$7151,$71ac,$7204,$7257,$72a5
	dc.w	$72ef,$7335,$7376,$73b3,$73eb,$741f,$744e,$7479
	dc.w	$749f,$74c1,$74de,$74f7,$750b,$751b,$7526,$752d
	dc.w	$7530,$752d,$7526,$751b,$750b,$74f7,$74de,$74c1
	dc.w	$749f,$7479,$744e,$741f,$73eb,$73b3,$7376,$7335
	dc.w	$72ef,$72a5,$7257,$7204,$71ac,$7151,$70f1,$708c
	dc.w	$7024,$6fb7,$6f45,$6ed0,$6e56,$6dd8,$6d55,$6ccf
	dc.w	$6c44,$6bb5,$6b22,$6a8b,$69ef,$6950,$68ac,$6805
	dc.w	$6759,$66aa,$65f6,$653f,$6483,$63c4,$6301,$623a
	dc.w	$6170,$60a1,$5fcf,$5ef9,$5e20,$5d43,$5c62,$5b7e
	dc.w	$5a96,$59ab,$58bc,$57ca,$56d4,$55db,$54df,$53df
	dc.w	$52dd,$51d7,$50ce,$4fc2,$4eb2,$4da0,$4c8b,$4b72
	dc.w	$4a57,$4939,$4818,$46f5,$45ce,$44a5,$437a,$424b
	dc.w	$411b,$3fe7,$3eb1,$3d79,$3c3f,$3b02,$39c2,$3881
	dc.w	$373d,$35f8,$34b0,$3366,$321a,$30cc,$2f7d,$2e2b
	dc.w	$2cd8,$2b83,$2a2c,$28d4,$277a,$261f,$24c2,$2364
	dc.w	$2204,$20a3,$1f41,$1ddd,$1c79,$1b13,$19ad,$1845
	dc.w	$16dc,$1573,$1408,$129d,$1131,$0fc5,$0e58,$0cea
	dc.w	$0b7c,$0a0d,$089e,$072f,$05c0,$0450,$02e0,$0170
	ds.w	30
GreetGlyphs:					; offset in GreetFont, ' ' to 'Z'
	dc.w	$022e,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$022c,$0228,$0000
	dc.w	$0214,$0216,$0218,$021a,$021c,$021e,$0220,$0222
	dc.w	$0224,$0226,$022a,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0002,$0004,$0006,$0008,$000a,$000c
	dc.w	$000e,$0010,$0012,$0014,$0016,$0018,$001a,$001c
	dc.w	$001e,$0020,$0022,$0024,$0026,$0208,$020a,$020c
	dc.w	$020e,$0210,$0212

	include	"data/texts/greetings.s"

*----------------------------------------------------------------------
* Periods of 36 notes, entry 0 is unused
*----------------------------------------------------------------------
PeriodTable:
	dc.w	0,856,808,762,720,678,640,604,570,538,508,480
	dc.w	453,428,404,381,360,339,320,302,285,269,254,240
	dc.w	226,214,202,190,180,170,160,151,143,135,127,120
	dc.w	113
ModulePtr:
	dc.l	MusicModule
Speed:						; frames per row
	dc.w	$0006
TickCounter:
	dc.w	$0001
SongPos:
	dc.b	$00
SongPosL:
	dc.b	$00
SongLength:
	dc.b	$00
SongLengthL:
	dc.b	$00
SongRestart:
	dc.b	$00
SongRestartL:
	dc.b	$00
RowOffset:					; 0-$2f4, offset of the row in the pattern
	dc.w	$0000
BreakFlag:
	dc.b	$00
FilterState:
	dc.b	$00
DmaMask:					; channels to start on this row
	dc.w	$0000

*----------------------------------------------------------------------
* State of the four channels (see n_note .. n_dmabit)
*----------------------------------------------------------------------
Channel0:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0001
Channel1:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0002
Channel2:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0004
Channel3:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0008
SampleStarts:					; start address of the 31 samples
	ds.w	62

*----------------------------------------------------------------------
* Four masks of 16x14 pixels that let more and more of a letter through.
* Expanded in place to 4 planes by ExpandMasks.
*----------------------------------------------------------------------
DissolveMasks:
	dc.w	$0000,$0000,$0000,$0000,$0000,$ea40,$ffff,$ffff,$ea40,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$2000,$a400,$e940,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$eaa0,$9440,$4000,$0000
	dc.w	$8022,$d298,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$f258,$4904
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
DissolveMasksEnd:
	ds.w	168

	include	"copper/opening.s"
FlashDone:					; set to -1 at the end of a sequence
	dc.l	0
FlashListPtr:
	dc.l	FlashLists
FlashLists:					; flash, -1, flash, -1
	dc.l	CopFlash1
	dc.l	CopFlash2
	dc.l	CopFlash3
	dc.l	$ffffffff
	dc.l	CopFlash2
	dc.l	CopFlash1
	dc.l	CopBar
	dc.l	$ffffffff

	include	"copper/flash.s"

	include	"copper/rgbplasma.s"
PlaWavePhase1:
	dc.w	$0000
PlaWavePhase2:
	dc.w	$0000
PlaPhaseRed1:
	dc.w	$0000
PlaPhaseRed2:
	dc.w	$0000
PlaPhaseGreen1:
	dc.w	$0000
PlaPhaseGreen2:
	dc.w	$0000
PlaPhaseBlue1:
	dc.w	$0000
PlaPhaseBlue2:
	dc.w	$0000
PlaSetOffset:
	dc.l	0

*----------------------------------------------------------------------
* Five sets of 16 sine speeds
*----------------------------------------------------------------------
PlasmaSets:
	dc.w	12,8,4,-6,8,-2,2,2
	dc.w	10,6,-2,4,6,4,4,-2
	dc.w	20,28,8,-6,8,-22,2,2
	dc.w	20,16,-2,4,16,24,4,-2
	dc.w	6,4,8,-6,4,8,2,2
	dc.w	6,10,-2,4,16,8,8,-6
	dc.w	6,4,8,-2,6,4,8,-2
	dc.w	6,4,8,-4,16,8,-8,-6
	dc.w	8,10,-20,2,6,4,8,-4
	dc.w	6,4,-8,4,16,18,-8,-6
RgbCopPtrs:					; shown / hidden copper list
	dc.l	ChipScreen
	dc.l	$00078000

*----------------------------------------------------------------------
* One line of bitplane data: 8 pixels COLOR01, 8 pixels COLOR00, ...
*----------------------------------------------------------------------
StripePattern:
	dc.w	$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00
	dc.w	$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00,$ff00

	include	"data/tables/rgbplasma.s"

	include	"copper/vectorscroll.s"
VisibleLetters:					; five letters of 12 points
	ds.w	96
LastLetter:					; the new one is copied here
	ds.w	144

	include	"data/objects/vectorfont.s"

	include	"copper/endpart.s"
EndDarkPalette:
	dc.w	$0000,$000f,$000f,$008f
	dc.w	$0000,$000f,$000f,$008f
	dc.w	$0000,$000f,$000f,$008f
EndBrightPalette:
	dc.w	$0999,$0999,$0999,$0999
	dc.w	$0fff,$0fff,$0fff,$0fff
	dc.w	$0fff,$0fff,$0fff,$0fff
EndFadeCount:
	dc.w	$0000
EndTextPtr:
	dc.l	EndText

	include	"data/texts/endpart.s"
EndGlyphs:					; offset in EndFont, characters ' ' to 'z'
	dc.w	$004f,$0040,$0000,$0000,$0000,$004e,$0045,$0000
	dc.w	$004b,$004c,$0044,$0000,$004f,$004a,$0280,$0046
	dc.w	$000e,$0034,$0035,$0036,$0037,$0038,$0039,$003a
	dc.w	$003b,$003c,$0047,$0048,$0000,$0000,$004d,$0041
	dc.w	$0000,$0000,$0001,$0002,$0003,$0004,$0005,$0006
	dc.w	$0007,$0008,$0009,$000a,$000b,$000c,$000d,$000e
	dc.w	$000f,$0010,$0011,$0012,$0013,$0014,$0015,$0016
	dc.w	$0017,$0018,$0019,$0000,$0000,$0000,$0000,$0000
	dc.w	$0049,$001a,$001b,$001c,$001d,$001e,$001f,$0020
	dc.w	$0021,$0022,$0023,$0024,$0025,$0026,$0027,$0028
	dc.w	$0029,$002a,$002b,$002c,$002d,$002e,$002f,$0030
	dc.w	$0031,$0032,$0033
RibbonColourPos:
	dc.w	$0000
RibbonRainbow:
	dc.w	$0101,$0202,$0303,$0404,$0505,$0606,$0707,$0808,$0909,$0a0a,$0b0b,$0c0c,$0d0d,$0e0e,$0f0f,$0f1f
	dc.w	$0f2f,$0f3f,$0f4f,$0f5f,$0f6f,$0f7f,$0f8f,$0f9f,$0faf,$0fbf,$0fcf,$0fdf,$0fef,$0fff,$0fff,$0fff
	dc.w	$0fff,$0fff,$0fee,$0fdd,$0fcc,$0fbb,$0faa,$0f99,$0f88,$0f77,$0f66,$0f55,$0f44,$0f33,$0f22,$0f11
	dc.w	$0f00,$0e00,$0d00,$0c00,$0b00,$0a00,$0900,$0800,$0700,$0600,$0500,$0400,$0300,$0200,$0100,$0000
	dc.w	$0011,$0022,$0033,$0044,$0055,$0066,$0077,$0088,$0099,$00aa,$00bb,$00cc,$00dd,$00ee,$00ff,$01ff
	dc.w	$02ff,$03ff,$04ff,$05ff,$06ff,$07ff,$08ff,$09ff,$0aff,$0bff,$0cff,$0dff,$0eff,$0fff,$0fff,$0fff
	dc.w	$0fff,$0fff,$0eef,$0ddf,$0ccf,$0bbf,$0aaf,$099f,$088f,$077f,$066f,$055f,$044f,$033f,$022f,$011f
	dc.w	$000f,$000e,$000d,$000c,$000b,$000a,$0009,$0008,$0007,$0006,$0005,$0004,$0003,$0002,$0001,$0000
	dc.w	$0101,$0202,$0303,$0404,$0505,$0606,$0707,$0808,$0909,$0a0a,$0b0b,$0c0c,$0d0d,$0e0e,$0f0f,$0f1f
	dc.w	$0f2f,$0f3f,$0f4f,$0f5f,$0f6f,$0f7f,$0f8f,$0f9f
EndFont:
	incbin	"data/gfx/endfont_640x16x1.raw"	; 1280 bytes
ScrollFont:
	incbin	"data/gfx/scrollfont_320x256x3.raw"	; 30720 bytes
TextFont:
	incbin	"data/gfx/textfont_320x29x4.raw"	; 4640 bytes
SineTable:					; 1024 + 256 words, amplitude 32767
	incbin	"data/tables/sine1024.bin"	; 2560 bytes
GreetFont:
	incbin	"data/gfx/greetfont_320x25x1.raw"	; 1000 bytes
BobPath:					; 720 words, pyramid positions
	incbin	"data/tables/bobpath.bin"	; 1440 bytes
PictureWave:					; 256 words
	incbin	"data/tables/picturewave.bin"	; 512 bytes
RibbonSine:					; 256 words + overlap
	incbin	"data/tables/ribbonsine.bin"	; 578 bytes
TitlePicture:
	incbin	"data/gfx/title_224x234x5.raw"	; 32760 bytes
PlasmaRows:					; 256 words, cosine 0-127
	incbin	"data/tables/plasmarows.bin"	; 512 bytes
PlasmaRowOfs:					; 256 words, PlasmaRows converted to offsets
	ds.w	256
PlasmaPattern:
	incbin	"data/gfx/plasmapattern_320x128x4.raw"	; 20480 bytes
Logo:
	incbin	"data/gfx/logo_288x78x5.raw"	; 14040 bytes
