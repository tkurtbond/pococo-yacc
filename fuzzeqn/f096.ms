.EQ
delim $$
.EN
text before
.EQ (1)
rcol from a+b fwd
.sp -1
.EN
.EN.
text before
in line $"a\"b" 	 "q"$ and $hat under "q" lcol sqrt [ to$ more
.EQ (1)
.if \n(.j=0 .na
define f "x sup 2"
.EN rest
text before
. EQ
delim off
.nr TW +1*\n(38
.sp -1
gfont R
[ prod sub x
.if \n(81<\n(38 .nr 81 \n(38
.EN
