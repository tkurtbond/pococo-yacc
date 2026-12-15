text before
.PS
thru: 1
plain text
upper  \
Fileende
if 1 > 0 then { box } else { circle }
left
"\s+2big\s0" at last box .n
for i = 3 to 1 by -1 do X circle rad i X
define 1x {box}
print ME.x
circle radius .X $1 $1 X
upper rightmost
.lfline
copy "../../test/pic/lex/data.txt" thru { circle rad $1 } until "3"
circle
.PE
