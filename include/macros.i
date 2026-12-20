*----------------------------------------------------------------------
* Macros
*----------------------------------------------------------------------

* Wait until the blitter has finished (bit 14 of DMACONR = bit 6 of its
* first byte).  a6 = $dff000.
WAITBLIT	macro
.wait\@	btst.b	#6,DMACONR(a6)
	bne.s	.wait\@
	endm

* The same test written with the bit number 14: the 68000 uses the bit number
* modulo 8 for a byte in memory, so this is bit 6 again.  Some routines of the
* original were typed this way.  Given as data because an assembler may refuse
* "btst.b #14"; it only matters for the byte exact rebuild.
WAITBLIT14	macro
.wait\@	dc.w	$082e,14,DMACONR	; btst.b #14,DMACONR(a6)
	bne.s	.wait\@
	endm

* Copper list: load the pointer register pair \1 with the address \2, which
* must be inside the program.  (The detour over Image gives an absolute value
* even if the assembler considers labels as relocatable.)
COPPTR	macro
	dc.w	\1,(\2-Image+ORIGIN)>>16
	dc.w	\1+2,(\2-Image+ORIGIN)&$ffff
	endm
