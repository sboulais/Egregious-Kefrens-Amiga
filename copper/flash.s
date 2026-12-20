*----------------------------------------------------------------------
* copper/flash.s - the bar, quiet and in three intensities
*----------------------------------------------------------------------
CopBar:
	dc.w	$0307,$fffe			; wait line 3
	dc.w	COLOR00,$0447
	dc.w	$0407,$fffe			; wait line 4
	dc.w	COLOR00,$0558
	dc.w	$0507,$fffe			; wait line 5
	dc.w	COLOR00,$0669
	dc.w	$0607,$fffe			; wait line 6
	dc.w	COLOR00,$0558
	dc.w	$0707,$fffe			; wait line 7
	dc.w	COLOR00,$0447
	dc.w	$0807,$fffe			; wait line 8
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	COPPTR	COP2LCH,CopOpening
	dc.w	$ffff,$fffe			; end of list
CopFlash1:
	dc.w	$7307,$fffe			; wait line 115
	dc.w	COLOR00,$0044
	dc.w	$7507,$fffe			; wait line 117
	dc.w	COLOR00,$09ba
	dc.w	$7607,$fffe			; wait line 118
	dc.w	COLOR00,$0eef
	dc.w	$7707,$fffe			; wait line 119
	dc.w	COLOR00,$0447
	dc.w	$7807,$fffe			; wait line 120
	dc.w	COLOR00,$0558
	dc.w	$7907,$fffe			; wait line 121
	dc.w	COLOR00,$0669
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$7a07,$fffe			; wait line 122
	dc.w	COLOR00,$0558
	dc.w	$7b07,$fffe			; wait line 123
	dc.w	COLOR00,$0447
	dc.w	$7c07,$fffe			; wait line 124
	dc.w	COLOR00,$0000
	COPPTR	COP2LCH,CopOpening
	dc.w	$ffff,$fffe			; end of list
CopFlash2:
	dc.w	$6e07,$fffe			; wait line 110
	dc.w	COLOR00,$0222
	dc.w	$7007,$fffe			; wait line 112
	dc.w	COLOR00,$0333
	dc.w	$7207,$fffe			; wait line 114
	dc.w	COLOR00,$0555
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$09ba
	dc.w	$7507,$fffe			; wait line 117
	dc.w	COLOR00,$0eef
	dc.w	$7607,$fffe			; wait line 118
	dc.w	COLOR00,$0fff
	dc.w	$7707,$fffe			; wait line 119
	dc.w	COLOR00,$0fff
	dc.w	$7807,$fffe			; wait line 120
	dc.w	COLOR00,$0447
	dc.w	$7907,$fffe			; wait line 121
	dc.w	COLOR00,$0558
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$7a07,$fffe			; wait line 122
	dc.w	COLOR00,$0669
	dc.w	$7b07,$fffe			; wait line 123
	dc.w	COLOR00,$0669
	dc.w	$7c07,$fffe			; wait line 124
	dc.w	COLOR00,$0558
	dc.w	$7d07,$fffe			; wait line 125
	dc.w	COLOR00,$0447
	dc.w	$7e07,$fffe			; wait line 126
	dc.w	COLOR00,$0000
	COPPTR	COP2LCH,CopOpening
	dc.w	$ffff,$fffe			; end of list
CopFlash3:
	dc.w	$6d07,$fffe			; wait line 109
	dc.w	COLOR00,$0222
	dc.w	$6f07,$fffe			; wait line 111
	dc.w	COLOR00,$0333
	dc.w	$7107,$fffe			; wait line 113
	dc.w	COLOR00,$0555
	dc.w	$7307,$fffe			; wait line 115
	dc.w	COLOR00,$09ba
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$0eef
	dc.w	$7507,$fffe			; wait line 117
	dc.w	COLOR00,$0fff
	dc.w	$7607,$fffe			; wait line 118
	dc.w	COLOR00,$0fff
	dc.w	$7707,$fffe			; wait line 119
	dc.w	COLOR00,$0fff
	dc.w	$7807,$fffe			; wait line 120
	dc.w	COLOR00,$0fff
	dc.w	$7907,$fffe			; wait line 121
	dc.w	COLOR00,$0447
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$7a07,$fffe			; wait line 122
	dc.w	COLOR00,$0558
	dc.w	$7b07,$fffe			; wait line 123
	dc.w	COLOR00,$0559
	dc.w	$7c07,$fffe			; wait line 124
	dc.w	COLOR00,$0669
	dc.w	$7d07,$fffe			; wait line 125
	dc.w	COLOR00,$0669
	dc.w	$7e07,$fffe			; wait line 126
	dc.w	COLOR00,$0669
	dc.w	$7f07,$fffe			; wait line 127
	dc.w	COLOR00,$0559
	dc.w	$8007,$fffe			; wait line 128
	dc.w	COLOR00,$0558
	dc.w	$8107,$fffe			; wait line 129
	dc.w	COLOR00,$0447
	dc.w	$7f07,$fffe			; wait line 127
	dc.w	COLOR00,$0000
	COPPTR	COP2LCH,CopOpening
	dc.w	$ffff,$fffe			; end of list
