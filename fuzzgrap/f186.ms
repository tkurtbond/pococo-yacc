text before
.G1
.\"	+3 ns timing offset
next a at a 1, 1
m(2) "s" 3
-2
graph Second with .Frame.n at A.s
	line from (xh,y2) to (xh,y4)
x
coord x 0,100 y 0,100
	line from $1, cury to $1, cury-barht
line* 4 X
line arrow circle frame tick ticks grid gridline gridlines grids coord coords
.	ft R
.G2
text before
.G1
define dollar { $0 $10 $101 $ $x }
define mac { $1 + $2 }
.G2
