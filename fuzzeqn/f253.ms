.EQ
delim off
.EN
text before
.EQ I
.EN ~ union rcol
.if \(ts\n(.z\.nr 35 1m
.EQ
.EN.
text before
.EQ (1)
>=
.vs -3p
.if \n(.X>0 .do warn \nn(81<\n(38 .nr 81 \n(38
.x from
.EN rest
text before
.EQ
union up size .EN
( from integral rcol alpha gfont lpile
.EN
.EN
text before
. EQ
.nr 32 0
.EN rest
