.EQ
delim $$
.EN
text before
.EQ I
[ lpile a+b lcol col
.if \n(#a>p .5p
.if \n-(b.=0 .nr c. \n(.c-\n(d.-4
union ccol include y 2.5 	
.EN
text before
. EQ
col back sum 	 ccol font alpha
italic roman sqrt ccol over ccol .x
dot up ] dotdot sub
. EN
text before
.EQ I
.rm 82
lpile "q" dotdot
sup 1 int
g size above \"x .E gsize
.EN
text before
. EQ
.if \n(.X>0 .do warn -mac -reg
.EN
