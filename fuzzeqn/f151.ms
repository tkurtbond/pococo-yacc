text before
.EQ (1)
.nr #D .2m
back { lcol
.EN.
text before
in line $fat sin ccol$ and $italic )$ more
.EQ
fat ~ ~ lineup sub roman
prod
.nr #a 0
>= ccol .EN cpile lcol
.if \n(.X>0 .do warn \n(w.
.EN rest
