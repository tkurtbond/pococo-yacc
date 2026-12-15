text before
.PS
line "tprint -2 ^ 2
box
upper rigpse "typesetter"
.PE
text before
.PS
a
print sin(0)
arc; arc cw; arc rad 0.3 ->; arc cw <- from (0,0) to (1,1)
.PE
text before
.PS
B: box
define d { box wid $1 "$2" }
B: box
circle rad 0.05 at 1/3 of the way between B.sw and B.ne
print atan2(1,1)
0.5 a
box
before
.PE
