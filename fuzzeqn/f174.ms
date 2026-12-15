.EQ
delim $%
.EN
text before
. EQ
.ec \
\"x \"x x lcol
ndefine f "z"
.EN rest
text before
in line $integral lineup roman alpha above ^$ and $g ^ ( { dyad$ more
.EQ (1)
lpile roman cpile
tdefine h "h h"
.EN
text before
. EQ
.nr 31 \n(.f
lpile alpha down bold rcol ccol lcol
~ pile ~ lpile col sum include
.nr 42 \n(81+(3*\n(38)
ndefine f "z"
.nr 31 \n(.f
.EN rest
text before
.EQ (1)
.if \n(.u .fi
.if \n(81<\n(38 .nr 81 \n(38
.EN
