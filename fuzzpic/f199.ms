text before
.PS
define sq { box wid $1 "$2" }
define tri X line $1 X
box
reset; box
define e X X
.PE
text before
.PS
.lf
pair(wid 1, rad 2)
.PE
text before
.PS
box "unterminated
. PS
é box
tri(up 1)
box; move; box ht 0.3 wid 1 "two" "lines"; move
circle rad 0.05 at B.right; circle rad 05.1f%%, then a%", 65, 12.34)
box; move; box ht 0.3 wid 1 "two" "lines"; move
.PE
