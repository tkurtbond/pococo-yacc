text before
.G1
print z
line from 1992.5,940 to 1998,940
label top sprin 3
	if ( bestsofar == $2 ) then { 
x at 80,70
.G2
text before
.G1
.\"	+3 ns jitter around -3 ns timing offset
for i from 10 to 1 by -3 do { print i }
After nul.1
1 1
.p}
}
frame hs 140
copy "copy.dat" thru X "$1" at $2,$3 -21, 20
-21 from 10 to 50 by 10
.G2
text before
.G1
}
.G2
