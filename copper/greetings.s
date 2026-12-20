*----------------------------------------------------------------------
* copper/greetings.s - setup, continues in GreetCopper
*----------------------------------------------------------------------
CopGreetings:
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON1,$0001
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	BPL1PTH,$0007
	dc.w	BPL2PTH,$0007
	dc.w	BPLCON0,$2200			; 2 bitplanes
	dc.w	COP2LCH,GreetCopper>>16,COP2LCL,GreetCopper&$ffff
	dc.w	COPJMP2,$0000
