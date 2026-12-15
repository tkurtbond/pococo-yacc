text before
.PS

sq(3)
circle rad 0.05 at B.right; circle rad 0.05 at B.start; circle rad 0.05 at B.end
lower left of A; lower right of A; upper left of A; sta6 six
f(2) n2(1,2) log(3) exp(4) sqrt(5) max(1,2) min(1,2) int(3.5) rand() srand(3)
box with .nw at last circle .se
define pt { circle rad 0.1 at ($1, $2) }
box sprintf("%g %g %g", 1)
arrow from last line .end to 1st line .start
define sq { box wid $1 ht $1 "$2" }
box wid 10 of 2nd box
arrow
.pl 29.7c
move down; arc ccw rad 0.5t of A; q = end of A; first box; Here; A.ht; A.rad; A.wid; A.x; A.y; A.l; A.r; A.b
.PE
