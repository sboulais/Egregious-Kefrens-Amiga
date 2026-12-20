*----------------------------------------------------------------------
* copper/wavepicture.s - five interleaved bitplanes
*----------------------------------------------------------------------
CopWavePicture:
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPL1MOD,$00a0
	dc.w	BPL2MOD,$00a0
	dc.w	BPL1PTH,ChipScreen>>16,BPL1PTL,ChipScreen&$ffff
	dc.w	BPL2PTH,(ChipScreen+40)>>16,BPL2PTL,(ChipScreen+40)&$ffff
	dc.w	BPL3PTH,(ChipScreen+80)>>16,BPL3PTL,(ChipScreen+80)&$ffff
	dc.w	BPL4PTH,(ChipScreen+120)>>16,BPL4PTL,(ChipScreen+120)&$ffff
	dc.w	BPL5PTH,(ChipScreen+160)>>16,BPL5PTL,(ChipScreen+160)&$ffff
	dc.w	$7c09,$fffe			; wait line 124
	dc.w	BPLCON0,$5200			; 5 bitplanes
	dc.w	COLOR00,$0000
WaveColours:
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
	dc.w	$ffdf,$fffe			; wait line 255
	COPPTR	COP2LCH,CopLower
	dc.w	COPJMP2,$0000
