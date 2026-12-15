text before
.PS
print -o D.n
d
box
circle
arrow right; a
.PE
text before
.PS
lower left of A; lower right of A; upper left of A; start of A; A.start; A.end
define rec { if $1 > 0 then { box; rec($1 - 1) } }
circle
print
box at 1/2 of the way between A and B; noedge; text size 2; "a" spread
m
2

"centre"; "left" ljust at (0,1); "right" rjust at (1,1)
a
end
circle rad 0.05 at B.top; circle rad 0.05 at B.bottom; circle rad 0.0
copy thru % circle rad $1 %
arrow right 1 left down; move up; "text" ljust rjust above below center
.PE
text before
.PS
a
lower left of A; lower right of A; upper left of A; start of A; A.start; A.end
box spre()
circle rad 0.05 at B.right; circle rad 0.05 at B.start; circle rad 0.05 at B.end
box wid 4 c"; box "\fBbold\fP" ljust
q = sprintf("%g and %g", 1, 2); p = left of A; p = right of A; north of A; south of A; west of A
.PE
