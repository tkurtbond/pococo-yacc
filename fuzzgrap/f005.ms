text before
.G1
-16, 0
label bot "Olympic 400 Meter Run: Winning Times"
.G2
text before
.G1
-16, bottom solid
18, 60
10, 67
draw solid
k at 2,3
13, 60
label left "Heights in Feet"
coord log log
20 20 some
2 2
END
.G2
text before
.G1
xv = 3
b = 2
coord x 5,35 y 5, 35
	line from $1, $2/cmpft to $1, $4/cmpft
		deriv = tx*tx/ty
.G2
