text before
.PS
box
beforA: box; x = !1; y = 1 < 2; z = 2 > 1; [] ; box at 1/2 between A and B
box wid 1 +
circle rad 0.05 at B.right; circle rad 0.05 at B.start; circle rad 0.05 at B.end
print lastne	"x" {box}
bobar
.PE
text before
.PS
box \
after2
.PE
