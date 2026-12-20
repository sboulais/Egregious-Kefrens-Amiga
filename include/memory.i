*----------------------------------------------------------------------
* Work buffers.  They are NOT part of the program: the demo simply uses
* all the chip memory above its own image, at fixed addresses, and every
* part recycles the buffers of the previous one.
*----------------------------------------------------------------------
StackTop	equ	ORIGIN-4
ScrollBuffer	equ	$5910a		; scroller: 63 lines x 52 bytes (3 planes x 21 lines)
BubbleSprites	equ	$59e72		; sprite DMA data of the four bubble layers
RubberFramesA	equ	$5a600		; rubber cube: frames 0-4 of the 31 frame delay line
PlasmaCopA	equ	$60000		; one pixel plasma: copper list A
RubberFramesB	equ	$60000		; frames 5-17
PlasmaCopB	equ	$64000		; copper list B
PyrSpare	equ	$6bf08		; start of the area cleared by the pyramids
PyrExtents	equ	$6c000		; bounding box of each polygon (xmax,xmin,ymax,ymin)
PyrLines	equ	$6c800		; clipped edges x1,y1,x2,y2 ('Bp' = end of polygon)
PyrPoints	equ	$6d000		; projected corners, 8 bytes each
PyrFillList	equ	$6d800		; prepared register values of the fill blits
PyrLineList	equ	$6ec00		; prepared register values of the line blits
ObjDepths	equ	$6fc7e		; credits: rotated z,x of each point
ObjPoints	equ	$6fdae		; projected points x,y of the current object
ObjNormals	equ	$6fdce		; rubber cube: rotated face normals
EdgeFlags	equ	$6fede		; one byte per line: polygon left the screen on the right
ChipScreen	equ	$70000		; general purpose screen memory
RgbPlasmaCopA	equ	$70000		; RGB plasma: copper list A
GreetLine2	equ	$70028		; greetings: second line of the screen
VScrollScreenB	equ	$70c60		; second half of the double buffer
GreetLastLine	equ	$71f18		; last visible line
GreetNewLine	equ	$71f40		; hidden line where new text is printed
GreetScreenEnd	equ	$72148
GreetCopper	equ	$73000		; generated copper list
GreetOffsets	equ	$74000		; text converted to glyph offsets
StarScreenEnd	equ	$75ac0
StarData	equ	$76000		; 6 words of angles/speeds, then the star coordinates
PlasmaRamp	equ	$76500		; 256 colours with an intensity in the red nibble
PlasmaRampUsed	equ	$76610		; the only part that is ever non black
EndTextScreen	equ	$77878		; end part: text bitplane
ColourTable	equ	$78000		; plasma: 180 colours, repeated, then 15 darker copies
RgbPlasmaCopB	equ	$78000		; copper list B
RibbonCopper	equ	$78000		; ribbons: generated copper list
ColourShades	equ	$78168
CubeScreenEnd	equ	$78820
PyrBobs		equ	$7d480		; 80x65 pixel pyramid image, 4 planes
PyrBobsEnd	equ	$7d994
PyrMask		equ	$7e3bc		; cookie cut mask (all planes ORed)
PyrClearEnd	equ	$7e8d0
RubberCopper	equ	$7fb80		; generated copper list
CHIPEND		equ	$80000		; end of the 512 KB of chip memory
