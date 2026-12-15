text before
.G1
2
label right "Representatives (Plotted as \(sq)"
19, 27
label bot sprintf("%d count", 7)
thru X $1 X
coord b x 10,20 y -5,5
# a comment, then a line continued \
	thisy = thisy-1
next a at a 1, 1
.G2
text before
.G1
	line from (xl,y2) to (xh,y2)
wid 2
for i = 0.1 to 0.5 by 0.1 do X print i X
.G2
text before
.G1
grid from 1 to 2 left
v = 1
.G2
