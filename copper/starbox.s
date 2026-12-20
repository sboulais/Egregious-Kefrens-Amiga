*----------------------------------------------------------------------
* copper/starbox.s - two bitplanes = two star depths
*----------------------------------------------------------------------
CopStarbox:
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPL1PTH,$0007
	dc.w	BPL1PTL
StarBplL1:
	dc.w	$0000
	dc.w	BPL2PTH,$0007
	dc.w	BPL2PTL
StarBplL2:
	dc.w	$002c
	dc.w	BPLCON1,$0000
	dc.w	BPL1MOD,$002c
	dc.w	BPL2MOD,$002c
StarColours:
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	$7c09,$fffe			; wait line 124
	dc.w	BPLCON0,$2200			; 2 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	COPPTR	COP2LCH,CopLower
	dc.w	COPJMP2,$0000
