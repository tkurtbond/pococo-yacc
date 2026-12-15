.EQ
delim off
.EN
text before
. EQ
gsize +2
.ta \n(80u \n(81u 
f \n(31<\n(38 .nr 31 \n(38
.EN
text before
.EQ I
.de T# 00
include font lineup ( pile hat ] back
.nr 80 0
.nr 38 \w\f3font position\fP
.EQ
lpile ~ back 2.5 lpile hat
tdefine h "h h"
.if \n(.X>0 .do warn \n(w.
. EN
text before
. EQ
font 	 ^ ^ bold
 0
.nr 38 \wa
mark dyad font size g 	 font
ccol "a\"b"
left < x right > left nothing x right )
^
.EN
