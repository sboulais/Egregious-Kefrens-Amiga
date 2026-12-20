*----------------------------------------------------------------------
* copper/title.s - 5 bitplane title picture, 224x234
*----------------------------------------------------------------------
CopTitle:
	dc.w	SPR0PTH,$0000
	dc.w	SPR0PTL,$0000
	dc.w	SPR1PTH,$0000
	dc.w	SPR1PTL,$0000
	dc.w	SPR2PTH,$0000
	dc.w	SPR2PTL,$0000
	dc.w	SPR3PTH,$0000
	dc.w	SPR3PTL,$0000
	dc.w	SPR4PTH,$0000
	dc.w	SPR4PTL,$0000
	dc.w	SPR5PTH,$0000
	dc.w	SPR5PTL,$0000
	dc.w	SPR6PTH,$0000
	dc.w	SPR6PTL,$0000
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	DIWSTRT,$1c71
	dc.w	DIWSTOP,$34ff
	dc.w	DDFSTRT,$0050
	dc.w	DDFSTOP,$00b8
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0070
	dc.w	BPL2MOD,$0070
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COLOR00,$0000
TitleColours:
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COLOR08,$0000
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	COLOR12,$0000
	dc.w	COLOR13,$0000
	dc.w	COLOR14,$0000
	dc.w	COLOR15,$0000
	dc.w	COLOR16,$0000
	dc.w	COLOR17,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR20,$0000
	dc.w	COLOR21,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR24,$0000
	dc.w	COLOR25,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR28,$0000
	dc.w	COLOR29,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
	COPPTR	BPL1PTH,TitlePicture
	COPPTR	BPL2PTH,TitlePicture+28
	COPPTR	BPL3PTH,TitlePicture+56
	COPPTR	BPL4PTH,TitlePicture+84
	COPPTR	BPL5PTH,TitlePicture+112
	dc.w	$3709,$fffe			; wait line 55
	dc.w	BPLCON0,$5200			; 5 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$2109,$fffe			; wait line 33
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$ffff,$fffe			; end of list
