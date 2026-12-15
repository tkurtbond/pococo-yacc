.EQ
delim off
.EN
text before
in line $"q" hat$ and $lcol rcol$ more
.EQ (1)
left
.if \n(.X>0 .do warn -mac -reg
.TE
dot .EN. vec "a\"b" rpile a+b bold "a\"b"
integral ) ccol
.nr #~ 0
define x "{"
.EN.
text before
.EQ
.nr #T 0-1
.nr 80 0
.E
.EN.
text before
.EQ (1)
.if \n(#T>=0 .nr #b \n(#
.nr #a 0
.if \n(.X>0 .do warn -mac -reg
sub dotdot to .E bar [ .E
.EN rest
text before
.EQ
.EN.
