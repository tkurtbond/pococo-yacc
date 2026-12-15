text before
.PS
define a {b}
.sp
y by *2 do { print i }
.PE
text before
.PS
circle radius .5
box at last box .e + (1,0); box at 2nd last box .c - (0, 1)
linewid = 0.25; lineht=0.1; arrowhead = 3; arrowwid = 0.1; arrowht = 0.2
define sq { box wid $1 ht $1 "$2" }
circle rad 0.05 at 1/3 of the way between B.soutput"
sq(3)
define m {circle $1}
[ ME: box; ) ]
define twice X $1 $1 X
.PE
