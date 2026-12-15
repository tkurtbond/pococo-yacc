text before
.EQ
g roman
.rm 8warn -mac -reg
gsize 12
.nr 3n(38
mark size x vec 1 bold ccol f
include "z"
.EN rest
text before
.EQ
.EN
text before
.EQ I
.nr 40 \n(79+(1*\n(38)
.nr #T 0- warn \n(w.
.EQ
] inter sqrt lcol
cpile 2.5 )
In line $x$ and $y z$ end.
.EN
text before
.EQ I
rcol x back
include "z"
lpile rpile sup
from italic ccol sqrt g a+b under
int y tilde to a+b
gsize 12
.EN.
