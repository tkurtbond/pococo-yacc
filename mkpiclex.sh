#!/bin/sh
# mkpiclex.sh: regenerate PicS.Mod from PicLex.part and build picdump and picparse
set -e
top=$(cd "$(dirname "$0")" && pwd)
cd "$top" && python3 -I mkscan.py Pic pic-lex pic-lex/Pic.ATG pic-lex/PicLex.part
cd pic-lex
[ PicP.Mod -nt Pic.ATG ] || "${POCOCO:?set POCOCO to the pococo-r checkout}/build/pococo" -frames "$POCOCO/frames" Pic.ATG > gen.log
poc -library-path "${POCLIB:-$HOME/.local/lib/poc}" -o picdump PicDump.Mod
poc -library-path "${POCLIB:-$HOME/.local/lib/poc}" -o picparse PicMain.Mod
