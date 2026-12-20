*======================================================================
*
*	EGREGIOUS  -  a demo by KEFRENS for the Amiga 500
*	Released at the Anarchy/Silents/Crystal party, X-mas 1991
*
*	Coding                       Laxity
*	Additional coding (pyramids) Vention
*	Graphics                     R.W.O
*	Music                        S.L.L
*
*	Source code reconstructed from the executable.  Labels and comments
*	are new, the instructions are the original ones.
*
*======================================================================
*
* Assembler: HiSoft Devpac (GenAm).
*
* 1. Assemble this file to disk as "egregious.bin".  Because of the ORG the
*    code only works at address $10804.
* 2. Assemble "loader.s" to disk as "Egregious": it includes egregious.bin
*    and makes a normal program that can be started from the CLI.
*
* The current directory must be the one of this file, or add an INCDIR.
*
* Nothing may be optimised if you want exactly the original bytes back: all
* the sizes are written in full and the optimiser is switched off below.

	opt	o-			; no optimisation

	ifnd	ORIGIN
ORIGIN	equ	$10804			; load address of the original
	endc

	include	"include/custom.i"	; hardware registers, structures
	include	"include/memory.i"	; fixed work buffers
	include	"include/macros.i"

	org	ORIGIN
Image:

	include	"include/parts.i"	; all the code and data

ProgramEnd:				; $5910a, also the start of ScrollBuffer

	ifgt	ProgramEnd-Image+ORIGIN-ScrollBuffer
* If you add code or data, the program grows into its own work buffers.  Put
* a lower ORIGIN above, and the same value in loader.s.
	fail
	endc

	end
