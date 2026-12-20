*----------------------------------------------------------------------
* src/music_data.s - the music module (146 KB)
* "take-no-fab" by S.L.L, 33 positions, 23 patterns, 31 instruments.
* ProTracker module whose pattern data was packed to 3 bytes per note by
* Laxity's own tracker (see tools/lax2mod.py for the format).
*----------------------------------------------------------------------
MusicModule:
	incbin	"data/music/take-no-fab.lax"	; 146522 bytes
