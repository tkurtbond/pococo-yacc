text before
.PS
print 1 <= 1
box; move)
print 2^0.5
print A.x
box "TROFF"
twice(move;)
copy "../../files/pic-thru.dat" thru pt
define b {line}
.PE
text before
.PS
[ box ]
arrow "above" "on top of" "below"
circle rad -1
.PE
text before
.PS
if x == 2 then X arc X
1 b
[ ME: box; ) ]
for i = 3 to 1 by -1 do X circle rad i X
1 b
box sprintf("%g %g %g", 1)
reset boxwid 1 do { print i }
.PE
