*----------------------------------------------------------------------
* copper/blank.s - empty middle window, shown while a part prepares itself
*----------------------------------------------------------------------
CopBlank:
	dc.w	$ffdf,$fffe			; wait line 255
	COPPTR	COP2LCH,CopLower
	dc.w	COPJMP2,$0000
