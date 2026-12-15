text before
.PS
copy thru % circle rad $1 %
box
box
  / | \e
print 1 && 0
box sprintf("a%db%sc %g", 3, 4)
.PE
text before
.PS
circle rad 0.05 at (B.x, B.y + 1)
boxw
if 2 < 1 then { circle } else { box }
box
upper right
circle
x == y; x != y; x >= y; x <= y; x && y; x || y; !x; x += 1; x -= 1; x *= 2; x /= 2; x %= 3; 2^3
box
outer(rad 3, wid 4)
.PE
text before
.PS
arrow "below" below; move
d
after
line <-> down 1 "height " rjust
print ME.x
circle rad 0.05 at (B.x, B.y + 1)
arrow "below" below; move
before
arrow "above" abor
m
print 1234+ (0.5,0) ]
.PE
