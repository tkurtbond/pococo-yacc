text before
.G1
	sigy = sigy + ty; sigxy = sigxy + $1*ty
}
"Feet" at 2,21.5; arrow from 2
ticks left at 1 "%e", 2 "%10.3f"
2 2
tabbed
s = 5
le at 50,50
copyfor ty from .01 to .91 by .1 do {
.G2
text before
.G1
21, 0,50
-16, 20
10,f States" left .1
.G2
text before
.G1
-18, ,.5; blob at .5, .5; blob at 1,.5
line from b 10,-5 to b 20,5
	line from (xl,y2) to (xh,y2)
.G2
