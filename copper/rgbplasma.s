*----------------------------------------------------------------------
* copper/rgbplasma.s - setup; two manually armed sprites hide the edges
*----------------------------------------------------------------------
CopRgbPlasma:
	dc.w	DDFSTRT,$0028
	dc.w	DDFSTOP,$00d0
	dc.w	COLOR19,$0000
	dc.w	COLOR23,$0000
	dc.w	SPR0POS,$0038
	dc.w	SPR1POS,$00e0
	dc.w	SPR2POS,$002f
	dc.w	SPR3POS,$00e2
	dc.w	SPR0DATA,$ffff
	dc.w	SPR0DATB,$ffff
	dc.w	SPR1DATA,$ffff
	dc.w	SPR1DATB,$ffff
	dc.w	SPR2DATA,$ffff
	dc.w	SPR2DATB,$ffff
	dc.w	SPR3DATA,$ffff
	dc.w	SPR3DATB,$ffff
	dc.w	BPLCON2,$003f
	dc.w	COLOR01,$0000
	dc.w	BPL1MOD,$ffd4
	dc.w	COLOR00,$0000
	dc.w	BPL1PTH
RgbBplH:
	dc.w	$0000
	dc.w	BPL1PTL
RgbBplL:
	dc.w	$0000
	dc.w	$7d09,$fffe			; wait line 125
	dc.w	BPLCON0,$1200			; 1 bitplanes
	dc.w	COP2LCH
RgbCopH:
	dc.w	$0000
	dc.w	COP2LCL
RgbCopL:
	dc.w	$0000
	dc.w	COPJMP2,$0000
