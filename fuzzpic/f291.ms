text before
.PS
box at 1/2 of the way between A and B; noedge; text size 2; "a" spread
define rec { if $1 > 0 then { box; rec($1 - 1) } }
 1 by /2 do { print i }
.ft B
circle
.PE
text before
.PS
after2
x
.PE
