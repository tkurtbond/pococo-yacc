#!/bin/sh
# mkpicfull.sh: build upstream pic, unpatched, as oracle/picfull
set -e
src=${HEIRLOOM:?set HEIRLOOM to the heirloom-doctools source tree}
here=$(cd "$(dirname "$0")" && pwd); b=$here/picfb
rm -rf "$b"; mkdir "$b"
for f in arcgen blockgen boxgen circgen linegen movegen pltroff print \
    textgen version input main misc symtab for; do cp "$src/pic/$f.c" "$b"; done
cp "$src/pic/picy.y" "$src/pic/picl.l" "$b"
cd "$b"
bison -y -d -Wno-conflicts-sr -Wno-other -o picy.c picy.y
cp picy.h y.tab.h
flex -t picl.l > lex.c
cc -std=gnu17 -O1 -g -w -I"$src/pic" -I"$src/include" -I. *.c -lm -o "$here/picfull"
