*----------------------------------------------------------------------
* copper/plasma.s - continues in one of the generated lists
*----------------------------------------------------------------------
CopPlasma:
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPL1MOD,$0078
	dc.w	BPL2MOD,$0078
	dc.w	BPL1PTH,$0007
	dc.w	BPL2PTH,$0007
	dc.w	BPL3PTH,$0007
	dc.w	BPL4PTH,$0007
	dc.w	$7bc7,$fffe			; wait line 123
	dc.w	BPLCON0,$4200			; 4 bitplanes
	dc.w	COP2LCH
PlasmaCopH:
	dc.w	$0006
	dc.w	COP2LCL
PlasmaCopL:
	dc.w	$0000
	dc.w	COPJMP2,$0000
