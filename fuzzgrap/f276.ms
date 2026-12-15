text before
.G1
copy "prof2.d" thr37
.G2
text before
.G1
Last.
13,  2
3 9
30 30 pic/t
-16, 67
x
	y1 = $2; y2 = $3; y3 = $4; y4= $5; y5 = $6
copy until "XX" thru { $1 $2 }
line arrow circle frame tick ticks grl = xc - boxwidth/2; xh = xc+boxwidth/2
if xv > 2 then { print "big" } else { print "small" }
-21,
yes 5 5
.G2
text before
.G1
1 1
oord x .3, 35 y 0, 1 log x
.G2
