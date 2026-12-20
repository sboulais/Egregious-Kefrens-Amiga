*----------------------------------------------------------------------
* data/objects/vectorfont.s - vector font '@' (space), 'A'-'Z'
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* 12 points (x,z) per letter; x is negated at startup
*----------------------------------------------------------------------
VectorFont:
	dc.w	$0000
VectorFontX:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$ffc4
	dc.w	$0064,$ffd8,$ff9c,$0028,$ff9c,$003c,$0064,$0014,$0064,$000f,$003c,$fff6
	dc.w	$003c,$fff9,$0014,$000a,$0014,$0005,$ffc4,$fffb,$ffc4,$ffec,$0064,$ffc4
	dc.w	$ff9c,$003c,$ff9c,$0014,$0000,$003c,$0064,$ffc4,$0064,$ffc4,$ffd8,$ffec
	dc.w	$ffd8,$ffec,$003c,$000a,$003c,$ffec,$0000,$000a,$ffc4,$ffc4,$ffc4,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$003c,$0064,$003c,$0028,$0014,$0028,$0014,$003c,$ffec
	dc.w	$003c,$ffec,$ffc4,$0014,$ffc4,$0014,$ffd8,$003c,$ffd8,$003c,$ff9c,$ffc4
	dc.w	$ff9c,$0014,$ff9c,$003c,$ffc4,$003c,$003c,$0014,$0064,$ffc4,$0064,$ffc4
	dc.w	$ffd8,$ffec,$ffd8,$ffec,$003c,$0014,$003c,$0014,$ffc4,$ffc4,$ffc4,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$003c,$0064,$003c,$003c,$ffec,$003c,$ffec,$0014,$0014
	dc.w	$0014,$0014,$ffec,$ffec,$ffec,$ffec,$ffc4,$003c,$ffc4,$003c,$ff9c,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$ffec,$0064,$ffec,$0014,$0014,$0014,$0014,$ffec,$ffec
	dc.w	$ffec,$ffec,$ffc4,$003c,$ffc4,$003c,$ff9c,$003c,$ff9c,$003c,$ff9c,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$003c,$0064,$003c,$ffec,$0000,$ffec,$0000,$0014,$0014
	dc.w	$0014,$0014,$003c,$ffec,$003c,$ffec,$ffc4,$003c,$ffc4,$003c,$ff9c,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$ffec,$0064,$ffec,$0014,$0014,$0014,$0014,$0064,$003c
	dc.w	$0064,$003c,$ff9c,$0014,$ff9c,$0014,$ffec,$ffec,$ffec,$ffec,$ff9c,$ffc4
	dc.w	$ff9c,$ffc4,$ffc4,$ffec,$ffc4,$ffec,$003c,$ffc4,$003c,$ffc4,$0064,$003c
	dc.w	$0064,$003c,$003c,$0014,$003c,$0014,$ffc4,$003c,$ffc4,$003c,$ff9c,$ffec
	dc.w	$ff9c,$ffec,$ffc4,$0014,$ffc4,$0014,$003c,$ffec,$003c,$ffec,$0014,$ffc4
	dc.w	$0014,$ffc4,$003c,$ffec,$0064,$0014,$0064,$003c,$003c,$003c,$ff9c,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$ffec,$0064,$ffec,$0000,$0014,$0064,$003c,$0064,$0014
	dc.w	$0000,$003c,$ff9c,$0014,$ff9c,$ffec,$0000,$ffec,$ff9c,$ffec,$ff9c,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$003c,$0064,$003c,$003c,$ffec,$003c,$ffec,$ff9c,$ffec
	dc.w	$ff9c,$ffec,$ff9c,$ffec,$ff9c,$ffec,$ff9c,$ffec,$ff9c,$ffec,$ff9c,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$ffec,$0064,$ffec,$ffc4,$0000,$0000,$0014,$ffc4,$0014
	dc.w	$0064,$003c,$0064,$003c,$ff9c,$0014,$ff9c,$0000,$ffec,$ffec,$ff9c,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$ffec,$0064,$ffec,$ffc4,$0014,$0064,$003c,$0064,$003c
	dc.w	$ff9c,$0014,$ff9c,$0014,$003c,$ffec,$ff9c,$ffec,$ff9c,$ffec,$ff9c,$ffc4
	dc.w	$ff9c,$003c,$ff9c,$003c,$0064,$ffc4,$0064,$ffc4,$ffd8,$ffec,$ffd8,$ffec
	dc.w	$003c,$0014,$003c,$0014,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4
	dc.w	$ff9c,$0014,$ff9c,$003c,$ffc4,$003c,$ffec,$0014,$0014,$ffec,$0014,$ffec
	dc.w	$0064,$ffc4,$0064,$ffc4,$ffec,$0014,$ffec,$0014,$ffc4,$ffc4,$ffc4,$ffc4
	dc.w	$ff9c,$003c,$ff9c,$003c,$0064,$ffc4,$0064,$ffc4,$ffd8,$ffec,$ffd8,$ffec
	dc.w	$003c,$0000,$003c,$0000,$0014,$0014,$0014,$0014,$ffc4,$ffc4,$ffc4,$ffc4
	dc.w	$ff9c,$ffc4,$0064,$ffec,$0064,$ffec,$ffc4,$0000,$ffc4,$ffec,$0000,$0014
	dc.w	$0064,$003c,$0064,$0014,$0000,$003c,$ff9c,$003c,$ff9c,$003c,$ff9c,$ffc4
	dc.w	$ff9c,$003c,$ff9c,$003c,$ffc4,$ffec,$ffc4,$ffec,$ffec,$003c,$ffec,$003c
	dc.w	$0064,$ffc4,$0064,$ffc4,$003c,$0014,$003c,$0014,$0014,$ffc4,$0014,$ffc4
	dc.w	$ff9c,$003c,$ff9c,$003c,$ffc4,$0014,$ffc4,$0014,$0064,$ffec,$0064,$ffec
	dc.w	$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4
	dc.w	$ff9c,$ffec,$ff9c,$ffec,$0028,$0000,$003c,$0014,$003c,$0014,$ff9c,$003c
	dc.w	$ff9c,$003c,$0064,$0000,$0064,$ffe2,$005a,$ffce,$0046,$ffc4,$0028,$ffc4
	dc.w	$ff9c,$ffc4,$0028,$ffec,$0064,$0014,$0064,$003c,$0028,$003c,$ff9c,$0014
	dc.w	$ff9c,$0014,$001e,$0000,$003c,$ffec,$001e,$ffec,$ff9c,$ffec,$ff9c,$ffc4
	dc.w	$0064,$ffc4,$ff9c,$ffec,$ff9c,$ffec,$003c,$0000,$0000,$0014,$003c,$0014
	dc.w	$ff9c,$003c,$ff9c,$003c,$0064,$0014,$0064,$0000,$0014,$ffec,$0064,$ffc4
	dc.w	$ff9c,$ffec,$0000,$ffc4,$0064,$ffec,$0064,$0000,$0032,$0014,$0064,$003c
	dc.w	$0064,$0014,$0000,$003c,$ff9c,$0014,$ff9c,$0000,$ffce,$ffec,$ff9c,$ffc4
	dc.w	$ff9c,$ffec,$0000,$ffec,$0064,$0014,$0064,$0014,$0000,$003c,$ff9c,$0014
	dc.w	$ff9c,$0000,$ffe2,$ffec,$ff9c,$ffec,$ff9c,$ffec,$ff9c,$ffec,$ff9c,$ffc4
	dc.w	$ff9c,$003c,$ff9c,$003c,$ffc4,$ffec,$003c,$003c,$003c,$003c,$0064,$ffc4
	dc.w	$0064,$ffc4,$003c,$0014,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4,$ffc4
