text before
.PS
for i = -1 to -16 by *2 do { print i }
ellipse "document"
"here" at A.C
x
prminated
move left 0.1
L: line from B.c up 1 right 1
circle rad 1 at B.c; ellipse; arc cw -> <- <-> ; spline; line from 1,2 to 3,4 then up 2
sq

é box
.PE
text before
.PS
.B.t ; B.center; B.left; B.right
line <-> down 1 "height " rjust
define rec { if $1 > 0 then { box; rec($1 - 1) } }
arrow <-> frne e X X
.PE
text before
.PS
circle rad 0.2; move; ellipse wid 1 ht 0.4 "e"
arrow <-> from bottom of last ellipse to top of last circle
	.vs 2
box
# a c lower left of last ellipse to top of 1st box
x == y; x != y; x >= y; x <= y; x && y; x || y; !x; x += 1; x -= 1; x *= 2; x /= 2; x %= 3; 2^3
undefine a
box
.PF

box
define 1x {box}
p
print 1 && 0
move left 1i from left of last circle; box
ellipse
.PE
