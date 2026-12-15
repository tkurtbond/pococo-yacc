.EQ
delim $%
.EN
text before
.EQ
integral ( \"x over italic { ~
.nr #~  wide - \n(TW units
.nr 81 +\n(41
.nr 43 \n(82+(3*\n(38)
.nr 35 1nr 38 \wItem
.if \n(#T>=0 .nr #a \n(#T
.nr #D 0-1
.EN.
text before
in line $under font fwd include dot integral$ and $\"x right sqrt ] sup ] to "a\"b"$ more
.EQ
include pile 1
x
from ccol 	 bar
~ inter above lineup col
to rpile sup include \"x italic dot
fat fat above "a\"b" size matrix 	 down
.E
delim off
.EN
text before
in line $lcol up lcol$ and $inter up bold .E integral fwd }$ more
.EQ I
delim off
ndefine f "z"
. EN
text before
in line ${ right .EN. roman lpile down { under$ and $define g |f over y|$ more
.EQ
.nr 38 \wfoo1
] alpha int ^ left
f .E above } dotdot >=
right bold {
.EN
