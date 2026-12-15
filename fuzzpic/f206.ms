text before
.PS
arrow right 1 left down; move up; "text" ljust rjust above below center
define b {line}
box "été"
move to A.ne; box wid 0.2 ht 0.2
print A.x
.in .nw at last circle .se
line
move left 1i    O
line "this is" "a line"
arc from (0,0) to (0,0) rad 0
.pl 2copy "../../test/pic/lex/nonesuch"
copy "../../test/pic/lex/data.txt" thru d
undefine a
for j = 1 to 8 by *2 do { line }
.PE
text before
.PS
define pt { circle rad 0.1 at ($1, $2) }
a
0.5 a
.PE
text before
.PS
arc from (0,0) to (0,0) rad 0
copy thru { box wid $1 "$2" } until "end"
down
left
af d
box
print 1 == 1
box; move; box ht 0. 1 > 2
down
print B.end
spline right 1 then up 1 then right 1 ->
befve
plain text
copy "../../test/pic/lex/nonnd
.PE
