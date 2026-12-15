text before
.PS
x
printf("%.3f", 3.14159)
line
copy thru % circle rad $1 
box with .rom 1,2 to 3,4 then up 2
"centre"; "left" ljust at (0,1); "right" rjust at (1,1)
arrow "above" "below"; move
circle rad 0.2; move; ellipse wid 1 ht 0.4 "e"
box
 sprintf("%5.1e|", 12345)
to (1,1)
.PE
text before
.PS
arrow left 2
ellipse
before
B: b
.PE
text before
.PS
.pl 29.7c
circle rad 1 at B.c; ellipse; arc cw -> <- <-> ; spline; line from 1,2 to 3,4 then up 2
print 1 % 0
y
.PE
