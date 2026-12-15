#!/bin/sh
# mkpor.sh: build porpic, porgrap and poreqn, poroff's lexers with a token
# dump in place of the parser, from poroff's source tree in $POROFF
# (built first, so that build/gen holds its generated tables). porgrap
# gets the path of oracle/grap.defines, which the oracles use too: it
# shows up in a STRING token, so all three must read the same one.
set -e
D=$(cd "$(dirname "$0")" && pwd); top=$(dirname "$D")
P=${POROFF:?set POROFF to the poroff source tree}
lib=${POCLIB:-$HOME/.local/lib/poc}
mkdir -p "$D/obj/gen"
sed "s|@DEFINES@|$top/oracle/grap.defines|" "$D/PorGrap.Mod" > "$D/obj/gen/PorGrap.Mod"
poc1() { poc -OC -library-path "$lib" -import-path "$D" -import-path "$P/src" -import-path "$P/build/gen" -output-dir "$D/obj" "$@"; }
poc1 -o "$D/porpic" "$D/PorPic.Mod"
poc1 -o "$D/porgrap" "$D/obj/gen/PorGrap.Mod"
poc1 -o "$D/poreqn" "$D/poreqn.Mod"
