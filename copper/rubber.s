*----------------------------------------------------------------------
* copper/rubber.s - setup, continues in RubberCopper
*----------------------------------------------------------------------
CopRubber:
	dc.w	DDFSTRT,$0060
	dc.w	DDFSTOP,$00a0
	dc.w	BPL1MOD,$0012
	dc.w	BPL2MOD,$0012
	dc.w	BPLCON2,$0000
	dc.w	$7c09,$fffe			; wait line 124
	dc.w	BPLCON0,$2200			; 2 bitplanes
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COP2LCH,RubberCopper>>16,COP2LCL,RubberCopper&$ffff
	dc.w	COPJMP2,$0000
