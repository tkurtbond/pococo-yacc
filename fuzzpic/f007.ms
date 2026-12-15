text before
.PS

copy "../../test/pic/lex/inc.txt"
box sprintf("%c and %5.1f%%, then a%", 65, 12.34)
circle rad 0.2; move; ellipse wid 1 ht 0.4 "e"
ellipse "typesetter"
upper  \
line right 1 then down 0.5 then left 0.5
scale = 2.54
arrow from A.B.e to A.C.wrcle
arrow from lower right of last ellipse to top of 2nd box
pair(wid 1, rad 2)
defix
B: [ box; circle ]
.PE
text before
.PS
box; move; boht; circle rad 0.05 at B.start; circle rad 0.05 at B.end
circle rad 0.2; mod 1 ht 0.4 "e"
print atan2(1,1)
last
copy "../../test/pic/lex/data.txt" thru { circle rad $1 } until "3"
line <-> down 1 "height " rjust
A: box; x = !1; y = 1 < 2; z = 2 > 1; [] ; box at 1/2 between A and B
define tri X linat Here
print B.end
box
print L.start.x; print L.end.y; print Br(wid 1, rad 2)
"untermi
.PE
