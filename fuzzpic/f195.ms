text before
.PS
"x\ny"
box "TROFF"
line from bottom of A to top of A; arc ccw; arc clockwise; move to center of A
box
reset boxwid; box
.PE
text before
.PS
ellipse "document"
scale = 2.54
A: copy "/dev/null"
define twice X $1 $1 X
prirint int(-3.7)
reset; 
circle
x
lower left of A; lower right of A; upper left of A; start of A; A.start; A.end
.PE
