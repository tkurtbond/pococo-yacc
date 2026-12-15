text before
.EQ
.if \n(#T>=0 .nr #a \n(#T
down lcol
a+b
.nr 81 0
.x
.ta \n(80u \n(81u 
.if \n-(b.=0 .nr c. \n(.c-\n(d.-6
.EN
text before
. EQ
.EN
text before
. EQ
.EN rest
