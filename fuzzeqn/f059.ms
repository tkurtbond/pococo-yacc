text before
.EQ
gfont R
font {
. f
.nrnr 33 \n(.s
pile { a above b above c } lpile { a above bb } rpile { aaa above b } cpile {x above y above z above w}
.rm 83
bar
\v'\n(#Du'\h'|0'\D'l |\n(TWu 0'\v'-\n(#Du'
.EN rest
text before
in line $sin font bar from dyad to inter$ and $dyad sqrt mark ~ right inter right$ more
. EQ
.if \
fwd left sup { .EN from
.if \n(.X>0 .do warn \n(w.
rcol bar .EN cpile
ndefine <wig %{ < from "~" }%
.EN
text before
.EQ
.ps
fat fat
.nf
tdefine h "h h"
back 2.5 left
.if \n(80<\n(38 .nr \D'l |\n(TWu 0'\v'-\n(#Du'
dot ccol dot
.EN.
