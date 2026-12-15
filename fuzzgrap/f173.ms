text before
.G1
Male Officers 140
copy "army.d" thru { "\s-3$1\s+3" at $5,$4; }
	minx = min(minx,$1); maxx = max(maxx,$1);
.lf
21, 60
	}
ticks left from 0 to 250 by 50
if xv > 2 then { prin $2
ticks off
coord x 0, 35 y 0, 13
.G2
