text before
.G1
label bot "Year"
next a at a 0.5, 0.5
copy "army.d" thru { "\s-3$1\s+3" at $5,$4; }
i = 1; j = 5
.G2
text before
.G1
label left "Millions of Hosts" left .25
copy "army.d" thru { "\s-3$1\s+3" at $2,$4; }
for i from 1 to 3 do { print i }
	ty = $3 / cmpft
htick at 2,2
m(2) "s" 3
ticks bot out at .5, 1, 2, 5, 100
.G2
