text before
.PS
print 1 && 0
box
define a {b}
.PE
text before
.PS
end
print B.cbox; move; box
define sq { box wid $1 ht $1 "$2" }
define 2y {}
sq(1, one)
.PE
text before
.PS
define pt { circle rad 0.1 at ($1, $2) }
box with .nw at last circle .se
.PE
