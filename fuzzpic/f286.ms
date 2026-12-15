text before
.PS
"above" above at (2,0); "below" below at (2,0)
circle
a
circle
circle rad 0.2; move; ellipse wid 1 ht 0.4 "e"
box
define sq { box wid $1 ht $1 "$2" }
a
define 1x {box}
sq(3)
p PS
.PE
