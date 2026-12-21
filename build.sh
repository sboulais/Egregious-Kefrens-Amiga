#!/usr/bin/env bash
set -e
vasmm68k_mot -devpac -m68000 -Fbin -o egregious.bin egregious.s
vasmm68k_mot -devpac -m68000 -Fhunkexe -nosym -o Egregious loader.s
exit 0
