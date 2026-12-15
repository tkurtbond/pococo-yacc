text before
.PS
spline right 1 then up 1 then right 1 ->
box invis "x"; line invis right; arrow
ellipse
include "../../test/pic/lex/inc.txt"
ow
box
.PE
text before
.PS
circle rad 0.05 at Here
"above" above at (2,0); "below" below at (2,0)
arrow from lower left of last ellipse to top of 1st box
upper	right of last box
.lf
sq(3)
.PE
