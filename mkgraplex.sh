#!/bin/sh
# mkgraplex.sh: regenerate GrapS.Mod from GrapLex.part and build grapdump (and grapparse, if GrapMain.Mod exists)
set -e
top=$(cd "$(dirname "$0")" && pwd)
cd $top && python3 -I mkscan.py Grap grap-lex grap-lex/Grap.ATG grap-lex/GrapLex.part
cd grap-lex
[ GrapP.Mod -nt Grap.ATG ] || "${POCOCO:?set POCOCO to the pococo-r checkout}/build/pococo" -frames "$POCOCO/frames" Grap.ATG > gen.log
poc -library-path "${POCLIB:-$HOME/.local/lib/poc}" -o grapdump GrapDump.Mod
[ -f GrapMain.Mod ] && poc -library-path "${POCLIB:-$HOME/.local/lib/poc}" -o grapparse GrapMain.Mod
true
