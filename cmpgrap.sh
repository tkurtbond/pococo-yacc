#!/bin/sh
# cmpgrap.sh FILE...: compare graplex and grapdump's tokens on each file, run from its directory
top=$(cd "$(dirname "$0")" && pwd); w=$top/cmpout; mkdir -p $w
lib=$top/oracle/grap.defines
ok=0; bad=0
# A FILE that isn't found here is taken relative to $POROFF, poroff's
# source tree (the file lists name its test/cases that way); one that
# begins with a literal $HEIRLOOM/, relative to the heirloom-doctools tree
resolve() {
  case $1 in /*) echo "$1";; '$HEIRLOOM/'*) echo "${HEIRLOOM:?set HEIRLOOM to the heirloom-doctools source tree}/${1#\$HEIRLOOM/}";; *) if [ -e "$1" ]; then echo "$1"; else echo "${POROFF:?set POROFF to the poroff source tree}/$1"; fi;; esac
}
for g in "$@"; do
  f=$(resolve "$g")
  d=${CWD:-$(dirname "$f")}; b=$(realpath "$f")
  (cd "$d" && ${GRAPLEX:-$top/oracle/graplex} "$b" > $w/o.raw 2>$w/o.err; printf "\nstatus %s\n" $? >> $w/o.raw)
  (cd "$d" && $top/grap-lex/grapdump "$b" $lib > $w/m.raw 2>$w/m.err; printf "\nstatus %s\n" $? >> $w/m.raw)
  python3 -I $top/normgrap.py oracle $top/oracle/grapb/y.tab.h $w/o.raw > $w/o.n; grep '^status' $w/o.raw >> $w/o.n
  python3 -I $top/normgrap.py mine x $w/m.raw > $w/m.n; grep '^status' $w/m.raw >> $w/m.n
  if cmp -s $w/o.n $w/m.n; then ok=$((ok+1)); else bad=$((bad+1)); echo "DIFF $g"; diff $w/o.n $w/m.n | head -${DIFFN:-6}; fi
done
echo "same $ok differ $bad"
