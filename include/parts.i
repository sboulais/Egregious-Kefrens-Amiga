*----------------------------------------------------------------------
* The pieces of the demo, in their original memory order.  The order must
* be kept if a byte exact rebuild is wanted.
*----------------------------------------------------------------------
	include	"src/music_data.s"	; the music module (146 KB)
	include	"src/main.s"	; startup, sequencer, interrupt, screens shared by all parts
	include	"src/bubbles.s"	; rising bubbles made of reused sprites
	include	"src/scroller.s"	; bottom scroller, runs in the interrupt
	include	"src/replay.s"	; music replay routine (3 byte per note format)
	include	"src/credits.s"	; the authors' names as filled vector objects
	include	"src/greetings.s"	; "star wars" greetings list
	include	"src/starbox.s"	; "STARBOX": dots moving on the faces of a cube
	include	"src/pyramids.s"	; ten transparent pyramid bobs (by Vention)
	include	"src/cube.s"	; filled cube with vector objects on its faces
	include	"src/rgbplasma.s"	; blitter/copper RGB plasma
	include	"src/vectorscroll.s"	; perspective vector scroller
	include	"src/endpart.s"	; the plotter: chaos game fractal and text
	include	"src/wavepicture.s"	; the title picture on a sine wave
	include	"src/rubber.s"	; light sourced rubber cube
	include	"src/ribbons.s"	; filled sine ribbons
	include	"src/plasma.s"	; one pixel plasma
	include	"src/data.s"	; objects, main copper lists, texts and tables
