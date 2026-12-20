*----------------------------------------------------------------------
* copper/main.s - permanent part of the screen: logo, bars, scroller
*----------------------------------------------------------------------
CopMain:
	dc.w	SPR0PTH
BubbleSprPtrs:					; SPR0PTH value; the pointers are set by InitBubbles
	dc.w	$0000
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
	dc.w	DIWSTRT,$1c71
	dc.w	DIWSTOP,$34ff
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
LogoTop:					; first line of the logo
	dc.w	$1e07,$fffe			; wait line 30
	dc.w	BPLCON0,$5200			; 5 bitplanes
LogoBottom:					; line below the logo
	dc.w	$6c07,$fffe			; wait line 108
	dc.w	BPLCON0,$0200			; 0 bitplanes
BubbleColours:					; sprite colours of the four layers, first value + 2
	dc.w	COLOR29,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
	dc.w	COLOR25,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR21,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR17,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COLOR08,$0000
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	COLOR12,$0000
	dc.w	COLOR13,$0000
	dc.w	COLOR14,$0000
	dc.w	COLOR15,$0000
UpperBar:
	dc.w	$7607,$fffe			; wait line 118
	dc.w	COLOR00,$0447
	dc.w	$7707,$fffe			; wait line 119
	dc.w	COLOR00,$0558
	dc.w	$7807,$fffe			; wait line 120
	dc.w	COLOR00,$0669
	dc.w	$7907,$fffe			; wait line 121
	dc.w	COLOR00,$0558
	dc.w	$7a07,$fffe			; wait line 122
	dc.w	COLOR00,$0447
	dc.w	$7b07,$fffe			; wait line 123
	dc.w	COLOR00,$0000
	dc.w	BPLCON1,$0000
	dc.w	COP2LCH
PartCopH:					; address of the copper list of the current part
	dc.w	(CopTextPage-Image+ORIGIN)>>16
	dc.w	COP2LCL
PartCopL:
	dc.w	(CopTextPage-Image+ORIGIN)&$ffff
	dc.w	COPJMP2,$0000

*----------------------------------------------------------------------
* Not a copper list: source of the modulos
*----------------------------------------------------------------------
RippleTable:					; modulo of each line of the reflection, 0 = restart
	dc.w	-200,-200,-200,-200,-200,-200,-200,-200
	dc.w	-356,-356,-356,-356,-356,-200,-200,-200
	dc.w	-200,-356,-356,-356,-356,-200,-200,-200
	dc.w	-200,-200,-200,-200,-200,-356,0

*----------------------------------------------------------------------
* All the parts jump to this list at line 256
*----------------------------------------------------------------------
CopLower:
	dc.w	$3407,$fffe			; wait line 52
	dc.w	COLOR00,$0566
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$3507,$fffe			; wait line 53
	dc.w	COLOR00,$0677
	dc.w	$3607,$fffe			; wait line 54
	dc.w	COLOR00,$0788
	dc.w	$3707,$fffe			; wait line 55
	dc.w	COLOR00,$0677
	dc.w	$3807,$fffe			; wait line 56
	dc.w	COLOR00,$0566
	dc.w	$3907,$fffe			; wait line 57
	dc.w	COLOR00,$0344
	dc.w	$3a07,$fffe			; wait line 58
	dc.w	COLOR00,$0000
	dc.w	COLOR01,$03fa
	dc.w	COLOR02,$01d8
	dc.w	COLOR03,$01b7
	dc.w	COLOR04,$0186
	dc.w	COLOR05,$0165
	dc.w	COLOR06,$0144
	dc.w	COLOR07,$0122
	dc.w	BPL1PTH,(ScrollBuffer+2)>>16,BPL1PTL,(ScrollBuffer+2)&$ffff
	dc.w	BPL2PTH,(ScrollBuffer+54)>>16,BPL2PTL,(ScrollBuffer+54)&$ffff
	dc.w	BPL3PTH,(ScrollBuffer+106)>>16,BPL3PTL,(ScrollBuffer+106)&$ffff
	dc.w	BPL1MOD,$0070
	dc.w	BPL2MOD,$0070
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	$1007,$fffe			; wait line 16
	dc.w	BPLCON0
ScrollerBplcon:
	dc.w	$0200
	dc.w	COLOR17,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR21,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR25,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR29,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
	dc.w	$1d07,$fffe			; wait line 29
	dc.w	COLOR00,$0001
	dc.w	COLOR17,$0001
	dc.w	COLOR18,$0001
	dc.w	COLOR19,$0001
	dc.w	COLOR21,$0001
	dc.w	COLOR22,$0001
	dc.w	COLOR23,$0001
	dc.w	COLOR25,$0001
	dc.w	COLOR26,$0001
	dc.w	COLOR27,$0001
	dc.w	COLOR29,$0001
	dc.w	COLOR30,$0001
	dc.w	COLOR31,$0001
	dc.w	$1e07,$fffe			; wait line 30
	dc.w	COLOR00,$0002
	dc.w	COLOR17,$0002
	dc.w	COLOR18,$0002
	dc.w	COLOR19,$0002
	dc.w	COLOR21,$0002
	dc.w	COLOR22,$0002
	dc.w	COLOR23,$0002
	dc.w	COLOR25,$0002
	dc.w	COLOR26,$0002
	dc.w	COLOR27,$0002
	dc.w	COLOR29,$0002
	dc.w	COLOR30,$0002
	dc.w	COLOR31,$0002
	dc.w	$2007,$fffe			; wait line 32
	dc.w	COLOR00,$0003
	dc.w	COLOR17,$0003
	dc.w	COLOR18,$0003
	dc.w	COLOR19,$0003
	dc.w	COLOR21,$0003
	dc.w	COLOR22,$0003
	dc.w	COLOR23,$0003
	dc.w	COLOR25,$0003
	dc.w	COLOR26,$0003
	dc.w	COLOR27,$0003
	dc.w	COLOR29,$0003
	dc.w	COLOR30,$0003
	dc.w	COLOR31,$0003
	dc.w	$2207,$fffe			; wait line 34
	dc.w	COLOR00,$0004
	dc.w	COLOR17,$0004
	dc.w	COLOR18,$0004
	dc.w	COLOR19,$0004
	dc.w	COLOR21,$0004
	dc.w	COLOR22,$0004
	dc.w	COLOR23,$0004
	dc.w	COLOR25,$0004
	dc.w	COLOR26,$0004
	dc.w	COLOR27,$0004
	dc.w	COLOR29,$0004
	dc.w	COLOR30,$0004
	dc.w	COLOR31,$0004
	dc.w	$2507,$fffe			; wait line 37
	dc.w	COLOR00,$0005
	dc.w	COLOR17,$0005
	dc.w	COLOR18,$0005
	dc.w	COLOR19,$0005
	dc.w	COLOR21,$0005
	dc.w	COLOR22,$0005
	dc.w	COLOR23,$0005
	dc.w	COLOR25,$0005
	dc.w	COLOR26,$0005
	dc.w	COLOR27,$0005
	dc.w	COLOR29,$0005
	dc.w	COLOR30,$0005
	dc.w	COLOR31,$0005
	dc.w	COLOR01,$01db
	dc.w	COLOR02,$00b9
	dc.w	COLOR03,$0098
	dc.w	COLOR04,$0067
	dc.w	COLOR05,$0046
	dc.w	COLOR06,$0025
	dc.w	COLOR07,$0014
	dc.w	BPL1MOD
RippleModulos:
	dc.w	$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2607,$fffe			; wait line 38
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2707,$fffe			; wait line 39
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2807,$fffe			; wait line 40
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2907,$fffe			; wait line 41
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2a07,$fffe			; wait line 42
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2b07,$fffe			; wait line 43
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2c07,$fffe			; wait line 44
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2d07,$fffe			; wait line 45
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2e07,$fffe			; wait line 46
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$2f07,$fffe			; wait line 47
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$3007,$fffe			; wait line 48
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$3107,$fffe			; wait line 49
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$3207,$fffe			; wait line 50
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$3307,$fffe			; wait line 51
	dc.w	BPL1MOD,$ff38
	dc.w	BPL2MOD,$ff38
	dc.w	$3407,$fffe			; wait line 52
	dc.w	BPLCON0,$0200			; 0 bitplanes
	COPPTR	COP2LCH,CopMain
	dc.w	$ffff,$fffe			; end of list
