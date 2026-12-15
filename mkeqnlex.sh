#!/bin/sh
# mkeqnlex.sh: regenerate ES.Mod from ELex.part and build edump and eparse
set -e
top=$(cd "$(dirname "$0")" && pwd)
cd $top && python3 -I mkscan.py E eqn-lex eqn-lex/E.ATG eqn-lex/ELex.part
cd eqn-lex
[ EP.Mod -nt E.ATG ] || "${POCOCO:?set POCOCO to the pococo-r checkout}/build/pococo" -frames "$POCOCO/frames" E.ATG > gen.log
poc -library-path "${POCLIB:-$HOME/.local/lib/poc}" -o edump EDump.Mod
poc -library-path "${POCLIB:-$HOME/.local/lib/poc}" -o eparse EMain.Mod
