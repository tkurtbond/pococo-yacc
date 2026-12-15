text before
.PS
upper	right of last box
for i = -5 to -1 do { print i }
if 1 > 0 then { circle } else { box }
.PE
text before
.PS
box; move; box ht 0.3 wid 1 "two" "lines"; move
ellips1 b
. PS
"\s+2big\s0" at last box .n
define d  = 3; arrowwid = 0.1; arrowht = 0.2
copy thru { line $1 } until "end"
.PF
arrow "below" below; move
p = east of A; q = end of A; first box; Here; A.ht; A.rad; A.wid; A.x; A.y; A.l; A.r; A.b
.PE
text before
.PS
x = 1e999
box at last box .e + (1,0); box at 2nd last box .c - (0, 1)
D: [ box 
arrow "above" "below"; move
for i = -1 to -16 by *2 do { print i }
define d { box wid $1 "$2" }
line from B.c up 1 right 1
sq(2,(a,b))
line <-> down 1 "height " rjsetter"
"above" above at (2,0); "below" b B
print B.end
boxwid = 1.2; boxht = 0.4; box "big"
print 1
move left 0.1
.PE
