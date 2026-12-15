text before
.PS
box "unclosed
q(3)
print -2 ^ 2
box sprintf("%g and %g", 1.5, 2)
beforprint "MACRO" X
.PE
text before
.PS
arrow
.in
}
  wid 2
A: [ B: box; C: circle at B.e + (0.5,0) ]
boxwid = 1.2; boxht = 0.4; box "big"
print last box .rad
.PE
text before
.PS
ellipse "document"
B.n B.s B.e B.w B.ne B.nw B.se B.sw B.north B.top B.bot B.start B.end
circlee;)
box
circle rad 0.05 at 1/3 of the way between B.sw and B.ne
D:.sp
.P   O
.PE
