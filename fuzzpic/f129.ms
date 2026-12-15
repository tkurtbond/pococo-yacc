text before
.PS
.po 0
box
define b {line}
print B.start
box sprintf("%c and %5.1f%%, then a%", 65, 12.34)
.sp
include "../../test/pic/lex/inc.txt"
box wid 1 ht 1
.PE
