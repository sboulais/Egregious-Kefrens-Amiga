*----------------------------------------------------------------------
* copper/textpage.s - middle window: 4 bitplane text with bubbles
*----------------------------------------------------------------------
CopTextPage:
	dc.w	$7c09,$fffe			; wait line 124
	dc.w	BPLCON0,$1200			; 1 bitplanes
	dc.w	COLOR01,$0000
	dc.w	BPLCON2,$003f
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPL2PTH,(ChipScreen+44)>>16,BPL2PTL,(ChipScreen+44)&$ffff
	dc.w	BPL3PTH,(ChipScreen+88)>>16,BPL3PTL,(ChipScreen+88)&$ffff
	dc.w	BPL4PTH,(ChipScreen+132)>>16,BPL4PTL,(ChipScreen+132)&$ffff
	dc.w	BPLCON1,$0000
	dc.w	BPL1MOD,$0084
	dc.w	BPL2MOD,$0084
	dc.w	COLOR02,$07c5
	dc.w	COLOR03,$05b4
	dc.w	COLOR04,$04a3
	dc.w	COLOR05,$0394
	dc.w	COLOR06,$0284
	dc.w	COLOR07,$0174
	dc.w	COLOR08,$0aad
	dc.w	COLOR09,$088b
	dc.w	COLOR10,$077a
	dc.w	COLOR11,$0669
	dc.w	COLOR12,$0558
	dc.w	COLOR13,$0fff
	dc.w	COLOR14,$0447
	dc.w	COLOR15,$0336
	dc.w	$8409,$fffe			; wait line 132
	dc.w	BPLCON0,$4200			; 4 bitplanes
	dc.w	BPLCON2,$0000
	dc.w	BPL1PTH,ChipScreen>>16,BPL1PTL,ChipScreen&$ffff
	dc.w	COLOR01,$0ae7
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	BPLCON0,$0200			; 0 bitplanes
	COPPTR	COP2LCH,CopLower
	dc.w	COPJMP2,$0000
