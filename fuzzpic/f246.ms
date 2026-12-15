text before
.PS
box
D: circle rad 0.05 at B.n; circle rad 0.05 at B.ne; circle rad 0.05 at B.e
reset; 
"above" above at (2,0); "below" below at (2,0)
boxB.wid; print B.ht
arrow "above" above; move
circle rad 0.2; move; ellipse wid 1 ht 0.4 "e"
box sprintf("%g and %g", 1.5, 2)
if x == 2 then X arc X
define d { box wid $1 "$2" }
    O
.PE
