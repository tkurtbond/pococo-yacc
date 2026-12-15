text before
.PS
x = 3; y = x * 2 + 1; print y
circle rad 0.05 at Hearc cw <- from (0,0) to (1,1)
left
.B.t ; B.center; B.left; B.right
box
circle rad 0.05 at 1/2 <B.nw, B.se>
print last box .rnd(3)
for jrow down
circle rad 0.2; move; ellipse wid 1 ht 0.4 "e"
copy "../../test/pic/lex/data.txt" thru d
copy thru d
circle
for i = 5 to 5 by -1 do { print i }
.PE
