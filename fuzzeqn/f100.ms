.EQ
delim %%
.EN
text before
.EQ I
size sub left lcol [
e 8v
gfont from ^ pile >= sum cpile "q"
.if \n(.X>0 .do warn \n(w.
rcol gsize from dot dotdot
. EN
text before
.EQ
gsize 12
down sup
.nf
integral lcol lcol sub
g sup bar
.nr 3 0
delim @#
size lineup f sub size rcol { font
.EN.
text before
.EQ I
.el .ne 6v
dotdot tilde under prod matrix . integral
sum font
.if \n(.X>0 .do warn \n(w.
.EN rest
text before
.EQ (1)
.if \n(81<\n(38 .nr 
] "q" dyad lineup fat
sub . union dotdot int roman
cpile
delim $$
.nr 38 \wbb
.EN
