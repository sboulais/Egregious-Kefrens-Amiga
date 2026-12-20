*----------------------------------------------------------------------
* copper/cube.s - three interleaved bitplanes
*----------------------------------------------------------------------
CopCube:
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	BPL1PTH,$0007
	dc.w	BPL1PTL
CubeBplL:
	dc.w	$4410
	dc.w	BPL2PTH,ChipScreen>>16,BPL2PTL,ChipScreen&$ffff
	dc.w	BPL3PTH,ChipScreen>>16,BPL3PTL,ChipScreen&$ffff
	dc.w	BPL1MOD,$0058
	dc.w	BPL2MOD,$0058
	dc.w	COLOR01,$000a
	dc.w	COLOR02,$000d
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$000f
CubeColours:					; colours of the object on the face
	dc.w	COLOR05,$0a0a
	dc.w	COLOR06,$0f0f
	dc.w	COLOR07,$0d0d
	dc.w	$7c09,$fffe			; wait line 124
	dc.w	BPLCON0,$3200			; 3 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	COPPTR	COP2LCH,CopLower
	dc.w	COPJMP2,$0000
