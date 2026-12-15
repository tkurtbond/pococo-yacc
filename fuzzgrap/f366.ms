text before
.G1
10 100
	xc = $1; xl = xc - boxwidth/2; xh = xc+boxwidth/2
	line from $1+1,$2 to $1+1,0
line from 1992.5, 890 to 1992.5,940
coord x .3, 35 y .8, 60 log log
print rand() + max(1,2) + min(1,2) + int(3.7)
1 1
ticks at 1, 2 left
-16, 60
.G2
text before
.G1
copy "army.d" thru { "\s-3t "Deaths" left 0.2
10 0.1
.G2
text before
.G1
 50
box at 80,70
-10, 57
.G2
