#!/bin/sh
# mkeqn.sh: build eqnlex, upstream eqn (unpatched) with yyparse replaced by eqnlexdump.c
set -e
src=${HEIRLOOM:?set HEIRLOOM to the heirloom-doctools source tree}
here=$(cd "$(dirname "$0")" && pwd); b=$here/eqnb
rm -rf "$b"; mkdir -p "$b"
cd "$b"
bison -y -d -Wno-conflicts-sr -Wno-conflicts-rr -Wno-other -o e.c "$src/eqn/e.y"
mv e.h y.tab.h; rm e.c
for f in diacrit eqnbox font fromto funny glob integral io lex lookup mark matrix move over paren pile shift size sqrt text version; do
  cc -std=gnu17 -O1 -g -w -I. -I"$src/eqn" -I"$src/include" -c "$src/eqn/$f.c" -o $f.o
done
cc -std=gnu17 -O1 -g -w -I. -I"$src/eqn" -I"$src/include" -c "$here/eqnlexdump.c" -o eqnlexdump.o
cc *.o -lm -o "$here/eqnlex"
