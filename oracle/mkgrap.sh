#!/bin/sh
# mkgrap.sh: build graplex, upstream grap (unpatched but for where its
# temporary file and grap.defines are) with yyparse replaced by poroff's
# tools/graplexdump.c, which prints each token yylex returns
set -e
src=${HEIRLOOM:?set HEIRLOOM to the heirloom-doctools source tree}
here=$(cd "$(dirname "$0")" && pwd); b=$here/grapb
rm -rf "$b"; mkdir -p "$b" "$here/grapruns"
cp "$src/grap/grap.defines" "$here/grap.defines"
for f in coord for frame input label misc plot print ticks version; do cp "$src/grap/$f.c" "$b"; done
sed -e 's|^char\ttempfile\[\] = "/var/tmp/grapXXXXXX";$|char\ttempfile[] = "'"$here"'/grapruns/grapXXXXXX";|' \
  "$src/grap/main.c" > "$b/main.c"
grep -q grapruns "$b/main.c"
cd "$b"
bison -y -d -Wno-conflicts-sr -Wno-other -o grap.c "$src/grap/grap.y"
mv grap.h y.tab.h; rm grap.c
flex -t "$src/grap/grapl.l" > lex.c
cc -std=gnu17 -O1 -g -w -DLIBDIR="\"$here\"" -I"$src/grap" -I"$src/include" -I. \
  *.c "${POROFF:?set POROFF to the poroff source tree}"/tools/graplexdump.c -lm -o "$here/graplex"
# graplex-nosh: the same, with a system() that runs nothing, for fuzz input
cc -std=gnu17 -O1 -g -w -DLIBDIR="\"$here\"" -I"$src/grap" -I"$src/include" -I. \
  *.c "$POROFF/tools/graplexdump.c" "$here/nosystem.c" -lm -o "$here/graplex-nosh"
