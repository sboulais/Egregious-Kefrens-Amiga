*----------------------------------------------------------------------
* copper/credits.s - one bitplane, 352x290 pixels
*----------------------------------------------------------------------
CopCredits:
	dc.w	DIWSTRT,$1c71
	dc.w	DIWSTOP,$40ff
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	COLOR00,$0000
	dc.w	BPLCON1,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	BPLCON2,$0000
	dc.w	SPR0PTH,$0000
	dc.w	SPR0PTL,$0000
	dc.w	BPL1PTH,$0007
	dc.w	BPL1PTL
CredBplPtrL:					; low word of the bitplane pointer (double buffer)
	dc.w	$31d8
	dc.w	BPL1MOD,$0000
	dc.w	COLOR01
CredColour:					; colour computed from the distance
	dc.w	$000f
	dc.w	$1c09,$fffe			; wait line 28
	dc.w	BPLCON0,$1200			; 1 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$3409,$fffe			; wait line 52
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$ffff,$fffe			; end of list
