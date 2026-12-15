text before
.PS
undefine a
circle
0.5 a
box wid 4 ht 2; circle rad 0.2; move; ellipse wid 1 ht 0.4 "e"
reset{ circle } else { box }
for j = 1 to 8 by *2 do { line }
copy "../../test/pic/lex/data.txt" thru d
endrad 0.05 at Here
box; move; box ht 0.3 wid 1 "two" "lines"; move
print -2 ^ 2
circle rad 0.05 at (B.x, B.y + 1)
"a \"quoted\" one\twith tab \\ back"
1e3 .5 5. 0.5e+2 7i 1E-2
é box
 ore
.PE
text before
.PS
upper	right of last box
circle
B: [ box; circle ]
"\s+2big\s0" at last box .n
circle rad 0.05 at Here
copy thru { line $1 } until "end"
box; move; box ht 0.3 wid 1 "two" "lines"; move
sq(1, one)
E: [ ]
print int(3.7)
line; arc; arc cw; arrow
box
E: [ x = 1; box wid x ]
linx
.PE
