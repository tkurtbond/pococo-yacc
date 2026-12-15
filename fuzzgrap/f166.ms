text before
.G1
label left "Number of States" left .1
21, 50
cury = 0
1 1
yes 4 4
1 1
for i = 1 to 3 off
.G2
text before
.G1
label left "Enlisted_Men"
copy "states2.d" thru {
copy thru { box at $1,$2 } until "END"
print z
ticks right in at b -5 "low", 0, 5 "high"
coo7
vtick sands" left .25
ticks left 
-21, 50
2.5, 7
paren
plot "pt" at 2,10
ticks left in at 1 "bottommost tick", 2,3 "top tick"
.G2
text before
.G1
draw of solid
coord x 0,3 y 0,6
}
grid dotted
coord x .3, 35 y 0, 51 log x
frame invis ht .3 wid 5 bottom sor
label bot "Rank in Population"
21, 60
21, 67
.G2
