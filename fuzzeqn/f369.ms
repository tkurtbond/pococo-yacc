.EQ
delim %%
.EN
text before
.EQ (1)
.if \(ts\n(.z\(ts\(ts .ds #d nl
bar gfont
size dyad lineup font up ( x
mark bar dotdot sqrt up "q" left
.EN.
text before
.EQ I
matrix { lcol { 1 above 2 } ccol { x sup 2 above y } rcol { a above b over c } col { q above r } }
.nr 82 0
define f "x sup 2"
.nr TW \n(81
delim off
cpile include dyad sqrt ~ sqrt
to sin sqrt dotdot gsize
( } ccol ( sum
.EN
