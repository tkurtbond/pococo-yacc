text before
.PS
.po 0
A: box; x = !1; y = 1 < 2; z = 2 > 1; [] ; box at 1/2 between A and B
box
copy "../../test/pic/lex/data.txt" thru d
define pair X box $1; circle $2 X
arrow "on top of"; mjabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghij"
move down; arc ccw rad 0.5; ax "été"
undef sq
  box
print L.stx with .nw at last circle .se
q = sprintf("%w
.PE
