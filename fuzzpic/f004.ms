text before
.PS
.in
0
define 2y d
E: [ ]
copy "../../test/pic/lex/data.txt" thru { circle rad $1 } untily thru { box wid $1 "$2" } until "end"
box
A: copy "/dev/null"
 right
sq(1, 
.PE
text before
.PS
circle rad 0.05 at B.top; circle rad 0.05 at B.bottom; circle rad 0.05 at B.left
y
copy "../ ht 0.3 wid 1 "two" "lines"; move
arrow left 2
e b {line}
print 
.PE
