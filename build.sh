#!/bin/sh
# build.sh X dir: generate, instrument and compile dir/ctrace from dir/X.ATG
set -e
X=$1; D=$2
cd "$(dirname "$0")"
cd "$D"
"${POCOCO:?set POCOCO to the pococo-r checkout}/build/pococo" -frames "$POCOCO/frames" $X.ATG > gen.log 2>&1 || { cat gen.log; exit 1; }
grep -c warning gen.log || true
cd ..
python3 -I mkscan.py $X "$D" "$D/$X.ATG"
python3 -I inst.py $X "$D"
cd "$D"
poc -library-path "${POCLIB:-$HOME/.local/lib/poc}" -o ctrace ${X}Main.Mod
