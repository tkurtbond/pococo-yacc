text before
. EQ
.EN
.nr 38 \w26.4
.if \n(.X>0 .do warn \n(w.
.EQ
.EN
text before
.EQ
sqrt down matrix "a\"b" size lcol
include 2.5 col 1 "a\"b"
.in \n(.iu
cpile col hat lpile fwd .EN "a\"b"
.EN.
text before
.EQ (1)
.if \n(.X>0 .do warn \n(w.
. EN
text before
. EQ
.EQ
.EN rest
