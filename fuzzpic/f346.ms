text before
.PS
define pair X box $1; circle $2 X
box
[ru % circle rad $1 %
.PE
text before
.PS
2 x
D: circle rad 0.05 at B.n; circle rad 0.05 at B.ne; circle rad 0.05 at B.e
circle
2
copy "../../test/pic/lex/data.txt" thru { circle rad $1 } until "3"
define pt { circle rad 0.1 at ($1, $2) }
copy "../../test/pic/lex/data.txt" ^ 2
el .e + (1,0); box at 2nd last box .c - (0, 1)
arrow "this is" "an arrow"
arrow from lower right of last ellipse to top of 2nd box
L: line from B.c up 1 right 1
x
.PE
text before
.PS
move down; arc ccw rad 0.5; arc up
.ve" above at (2,0); "below" below at (2,0)
sc wid i/4 ht 0.2; move }
.PE
