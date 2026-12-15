#!/bin/sh
# cmpeqn.sh FILE...: compare eqnlex and edump's tokens on each file; a
# FILE.args holding -dXY gives both the delimiters
top=$(cd "$(dirname "$0")" && pwd); w=$top/cmpout; mkdir -p $w
ok=0; bad=0
# A FILE that isn't found here is taken relative to $POROFF, poroff's
# source tree (the file lists name its test/cases that way); one that
# begins with a literal $HEIRLOOM/, relative to the heirloom-doctools tree
resolve() {
  case $1 in /*) echo "$1";; '$HEIRLOOM/'*) echo "${HEIRLOOM:?set HEIRLOOM to the heirloom-doctools source tree}/${1#\$HEIRLOOM/}";; *) if [ -e "$1" ]; then echo "$1"; else echo "${POROFF:?set POROFF to the poroff source tree}/$1"; fi;; esac
}
for g in "$@"; do
  f=$(resolve "$g")
  d=$(dirname "$f"); b=$(realpath "$f"); opt=
  a=${f%.in}.args; [ -f "$a" ] && case $(cat "$a") in -d??) opt=$(cat "$a");; esac
  (cd "$d" && timeout 5 $top/oracle/eqnlex $opt "$b" 3>$w/o.raw >/dev/null 2>$w/o.err; printf "\nstatus %s\n" $? >> $w/o.raw)
  (cd "$d" && timeout 5 $top/eqn-lex/edump $opt "$b" > $w/m.raw 2>$w/m.err; printf "\nstatus %s\n" $? >> $w/m.raw)
  python3 -I $top/normeqn.py oracle $top/oracle/eqnb/y.tab.h $w/o.raw > $w/o.n; grep '^status' $w/o.raw >> $w/o.n
  python3 -I $top/normeqn.py mine x $w/m.raw > $w/m.n; grep '^status' $w/m.raw >> $w/m.n
  if cmp -s $w/o.n $w/m.n; then ok=$((ok+1)); else bad=$((bad+1)); echo "DIFF $g"; diff $w/o.n $w/m.n | head -${DIFFN:-6}; fi
done
echo "same $ok differ $bad"
