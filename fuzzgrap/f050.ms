text before
.G1
bars = -cury
ticks
	line from $1, cury to $1, cury-barht
.G2
text before
.G1
a = 1
s = 5
next B at 10,20
-21, 57
define box {
.\"	-3 ns timing offset
1{
draw A solid
2 2
"timing reference" b
.G2
text before
.G1
-21,el bot "Direction Field is $y prime = x sup 2 / y$"
de0,30
-21, 57
line from 1992.5, 890 to 1992.5,940
-21, 57
Line.om tx,ty to tx+scale, ty+scale*deriv
.G2
