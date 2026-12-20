*----------------------------------------------------------------------
* copper/ribbons.s - two bitplanes: outline and filled picture
*----------------------------------------------------------------------
CopRibbons:
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPLCON1,$0001
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
RibbonColours:
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	BPL1PTH,$0007
	dc.w	BPL1PTL
RibbonBplL1:
	dc.w	$0000
	dc.w	BPL2PTH,$0007
	dc.w	BPL2PTL
RibbonBplL2:
	dc.w	$0000
	dc.w	$7c09,$fffe			; wait line 124
	dc.w	BPLCON0,$2200			; 2 bitplanes
	dc.w	COLOR00,$0000
	dc.w	COP2LCH,RibbonCopper>>16,COP2LCL,RibbonCopper&$ffff
	dc.w	COPJMP2,$0000
