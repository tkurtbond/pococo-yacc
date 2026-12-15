#!/bin/sh
# cmp3.sh pic|grap|eqn FILE...: the C oracle's, my lexer's and poroff's
# tokens (and exit status) on each file; prints a class per file:
# ALL (all three same), POR (poroff alone differs), MINE (mine alone
# differs), BOTH (each differs from the other two), and the diffs with -v
top=$(cd "$(dirname "$0")" && pwd); w=${CMP3DIR:-$top/cmpout/3}; mkdir -p $w
lang=$1; shift
# A FILE that isn't found here is taken relative to $POROFF, poroff's
# source tree (the file lists name its test/cases that way); one that
# begins with a literal $HEIRLOOM/, relative to the heirloom-doctools tree
resolve() {
  case $1 in /*) echo "$1";; '$HEIRLOOM/'*) echo "${HEIRLOOM:?set HEIRLOOM to the heirloom-doctools source tree}/${1#\$HEIRLOOM/}";; *) if [ -e "$1" ]; then echo "$1"; else echo "${POROFF:?set POROFF to the poroff source tree}/$1"; fi;; esac
}
for g in "$@"; do
  f=$(resolve "$g")
  d=$(dirname "$f"); b=$(realpath "$f"); opt=
  case $lang in
  pic)  o="$top/oracle/piclex $b"; m="$top/pic-lex/picdump $b"; p="$top/poroff/porpic $b"
        norm=norm.py; yt=$top/oracle/picb/y.tab.h;;
  grap) o="${GRAPLEX:-$top/oracle/graplex} $b"; m="$top/grap-lex/grapdump $b $top/oracle/grap.defines"; p="$top/poroff/porgrap $b"
        norm=normgrap.py; yt=$top/oracle/grapb/y.tab.h;;
  eqn)  a=${f%.*}.args; [ -f "$a" ] && case $(cat "$a") in -d??) opt=$(cat "$a");; esac
        o="$top/oracle/eqnlex $opt $b"; m="$top/eqn-lex/edump $opt $b"; p="$top/poroff/poreqn $opt $b"
        norm=normeqn.py; yt=$top/oracle/eqnb/y.tab.h;;
  esac
  if [ $lang = eqn ]; then
    (cd "$d" && timeout 5 $o 3>$w/o.raw >/dev/null 2>$w/o.err; printf "\nstatus %s\n" $? >> $w/o.raw)
    (cd "$d" && timeout 5 $p >/dev/null 2>$w/p.raw; printf "\nstatus %s\n" $? >> $w/p.raw)
  else
    (cd "$d" && timeout 5 $o > $w/o.raw 2>$w/o.err; printf "\nstatus %s\n" $? >> $w/o.raw)
    (cd "$d" && timeout 5 $p > $w/p.raw 2>$w/p.err; printf "\nstatus %s\n" $? >> $w/p.raw)
  fi
  (cd "$d" && timeout 5 $m > $w/m.raw 2>$w/m.err; printf "\nstatus %s\n" $? >> $w/m.raw)
  for s in o p; do python3 -I $top/$norm oracle $yt $w/$s.raw > $w/$s.n; grep '^status' $w/$s.raw >> $w/$s.n; done
  python3 -I $top/$norm mine x $w/m.raw > $w/m.n; grep '^status' $w/m.raw >> $w/m.n
  om=0; op=0; mp=0
  cmp -s $w/o.n $w/m.n && om=1; cmp -s $w/o.n $w/p.n && op=1; cmp -s $w/m.n $w/p.n && mp=1
  if [ $om$op = 11 ]; then c=ALL; elif [ $om = 1 ]; then c=POR; elif [ $op = 1 ]; then c=MINE; elif [ $mp = 1 ]; then c=CONLY; else c=BOTH; fi
  echo "$c $g"
  if [ -n "$V" ] && [ $c != ALL ]; then
    [ $om = 0 ] && { echo "  -- oracle vs mine"; diff $w/o.n $w/m.n | head -${DIFFN:-6} | sed 's/^/  /'; }
    [ $op = 0 ] && { echo "  -- oracle vs poroff"; diff $w/o.n $w/p.n | head -${DIFFN:-6} | sed 's/^/  /'; }
  fi
done
