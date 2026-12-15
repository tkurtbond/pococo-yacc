text before
.PS
copy[ ]
D: [ box "x" ] with .nw at A.se
"\s+2big\s0" at last box .n
circle rad 0.05 at (B.x, B.y + 1)
xt
m right
"\s+2big\s0" at last box .n
2
box sprintf("a%db%sc %g", 3, 4)
arc from (0,0) to (0,0) rad 0
x = x + 1; print x
.PE
text before
.PS
print 1e10
0.5 a
0.2
after
copy thru { line $1 } until "end"
box with .nw at last circle .se
.PE
