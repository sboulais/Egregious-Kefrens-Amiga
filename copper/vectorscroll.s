*----------------------------------------------------------------------
* copper/vectorscroll.s - one screen displayed four times, 3 lines apart
*----------------------------------------------------------------------
CopVectorScroll:
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	BPLCON1,$0000
	dc.w	BPL1PTH,$0007
	dc.w	BPL1PTL
VScrollBplL1:
	dc.w	$0000
	dc.w	BPL2PTH,$0007
	dc.w	BPL2PTL
VScrollBplL2:
	dc.w	$0000
	dc.w	BPL3PTH,$0007
	dc.w	BPL3PTL
VScrollBplL3:
	dc.w	$0000
	dc.w	BPL4PTH,$0007
	dc.w	BPL4PTL
VScrollBplL4:
	dc.w	$0000
	dc.w	COLOR01,$0999
	dc.w	COLOR02,$0bbb
	dc.w	COLOR03,$0bbb
	dc.w	COLOR04,$0ddd
	dc.w	COLOR05,$0ddd
	dc.w	COLOR06,$0ddd
	dc.w	COLOR07,$0ddd
	dc.w	COLOR08,$0fff
	dc.w	COLOR09,$0fff
	dc.w	COLOR10,$0fff
	dc.w	COLOR11,$0fff
	dc.w	COLOR12,$0fff
	dc.w	COLOR13,$0fff
	dc.w	COLOR14,$0fff
	dc.w	COLOR15,$0fff
	dc.w	$9a07,$fffe			; wait line 154
	dc.w	BPLCON0,$4200			; 4 bitplanes
	dc.w	$e207,$fffe			; wait line 226
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	COPPTR	COP2LCH,CopLower
	dc.w	COPJMP2,$0000
