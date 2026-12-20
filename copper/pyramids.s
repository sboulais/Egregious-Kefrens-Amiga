*----------------------------------------------------------------------
* copper/pyramids.s - 4 bitplanes
*----------------------------------------------------------------------
CopPyramids:
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
PyrColours:
	dc.w	COLOR00,$0000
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
	dc.w	$7c09,$fffe			; wait line 124
	dc.w	BPLCON0,$4200			; 4 bitplanes
PyrBpl1:
	dc.w	BPL1PTH,ChipScreen>>16,BPL1PTL,ChipScreen&$ffff
PyrBpl2:
	dc.w	BPL2PTH,ChipScreen>>16,BPL2PTL,ChipScreen&$ffff
PyrBpl3:
	dc.w	BPL3PTH,ChipScreen>>16,BPL3PTL,ChipScreen&$ffff
PyrBpl4:
	dc.w	BPL4PTH,ChipScreen>>16,BPL4PTL,ChipScreen&$ffff
	dc.w	$ffdf,$fffe			; wait line 255
	COPPTR	COP2LCH,CopLower
	dc.w	COPJMP2,$0000
