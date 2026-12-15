text before
.G1
new  some
copy "400mpaitted from .5,0 to .5,1
.G2
text before
.G1
p,1
Before.
.G2
text before
.G1
ticks bot out from 0 to 35 by 5
label left , 50
log exp sin cos atan2 sqrt rand max min int print sprintf
.ps 12
.lf
5 10
thru X $1 X
yes 5 {
	line dotted from $1+.5,0 to $1+.5,$2
3 9
	next at $2, $3
}
.G2
