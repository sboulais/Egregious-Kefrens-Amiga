*----------------------------------------------------------------------
* copper/opening.s - screen opening animation
*----------------------------------------------------------------------
CopOpening:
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
	dc.w	DIWSTRT
OpenDiwstrt:					; first byte = top of the display window
	dc.w	$7871
	dc.w	DIWSTOP,$34d1
	dc.w	DDFSTRT,$0040
	dc.w	DDFSTOP,$00c8
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0090
	dc.w	BPL2MOD,$0090
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COLOR00,$0000
	dc.w	COLOR01,$01c0
	dc.w	COLOR02,$0190
	dc.w	COLOR03,$0170
	dc.w	COLOR04,$0160
	dc.w	COLOR05,$0140
	dc.w	COLOR06,$0130
	dc.w	COLOR07,$0eee
	dc.w	COLOR08,$0600
	dc.w	COLOR09,$0840
	dc.w	COLOR10,$0a62
	dc.w	COLOR11,$0c84
	dc.w	COLOR12,$0ea6
	dc.w	COLOR13,$09aa
	dc.w	COLOR14,$0ee0
	dc.w	COLOR15,$0899
	dc.w	COLOR16,$0669
	dc.w	COLOR17,$0558
	dc.w	COLOR18,$0447
	dc.w	COLOR19,$0336
	dc.w	COLOR20,$0225
	dc.w	COLOR21,$0224
	dc.w	COLOR22,$0113
	dc.w	COLOR23,$0112
	dc.w	COLOR24,$0788
	dc.w	COLOR25,$0677
	dc.w	COLOR26,$0566
	dc.w	COLOR27,$0455
	dc.w	COLOR28,$0344
	dc.w	COLOR29,$0233
	dc.w	COLOR30,$0122
	dc.w	COLOR31,$0011
	COPPTR	BPL1PTH,Logo
	COPPTR	BPL2PTH,Logo+36
	COPPTR	BPL3PTH,Logo+72
	COPPTR	BPL4PTH,Logo+108
	COPPTR	BPL5PTH,Logo+144
	dc.w	BPLCON0
OpenBplcon:
	dc.w	$0200
	dc.w	COP2LCH
OpenNextH:
	dc.w	(CopBar-Image+ORIGIN)>>16
	dc.w	COP2LCL
OpenNextL:
	dc.w	(CopBar-Image+ORIGIN)&$ffff
	dc.w	COPJMP2,$0000
