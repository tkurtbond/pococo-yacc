text before
.PS
move to A.ne; box wid 0.2 ht 0.2
A: box; x = !1; y = 1 < 2; z = 2 > 1; [] ; box at 1/2 between A and B
.PE
text before
.PS
arrow chop 0.1 from (0,0) to (1,1)
en
copy th0" at last box .n
define  ) circle
w
y
print 1 <= 1
define rec { if $1 > 0 then { box; rec($1 - 1) } }
arc from (0,0)ne $1 } until "end"
down
.PE
