*----------------------------------------------------------------------
* copper/endpart.s - 2 bitplanes of dots + 2 bitplanes of text
*----------------------------------------------------------------------
CopEndPart:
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
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	DIWSTRT,$2071
	dc.w	DIWSTOP,$40d1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON1,$0001
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	COLOR01,$000f
	dc.w	COLOR02,$000f
	dc.w	COLOR03,$008f
EndTextColours:
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$000f
	dc.w	COLOR06,$000f
	dc.w	COLOR07,$008f
	dc.w	COLOR08,$0000
	dc.w	COLOR09,$000f
	dc.w	COLOR10,$000f
	dc.w	COLOR11,$008f
	dc.w	COLOR12,$0000
	dc.w	COLOR13,$000f
	dc.w	COLOR14,$000f
	dc.w	COLOR15,$008f
	dc.w	$2c11,$fffe			; wait line 44
	dc.w	BPLCON0,$4200			; 4 bitplanes
	dc.w	BPL1PTH
EndBplH1:
	dc.w	$0007
	dc.w	BPL1PTL
EndBplL1:
	dc.w	$0000
	dc.w	BPL2PTH
EndBplH2:
	dc.w	$0007
	dc.w	BPL2PTL
EndBplL2:
	dc.w	$0000
	dc.w	BPL3PTH,(ChipScreen+30840)>>16,BPL3PTL,(ChipScreen+30840)&$ffff
	dc.w	BPL4PTH,(ChipScreen+30880)>>16,BPL4PTL,(ChipScreen+30880)&$ffff
	dc.w	$ffdf,$fffe			; wait line 255
	dc.w	$2c11,$fffe			; wait line 44
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$ffff,$fffe			; end of list
