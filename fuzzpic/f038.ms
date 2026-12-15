text before
.PS
left
B: [ box; circle ]
#<->O<->#
arrow left 2
define outer { pair($2, $1) }
xsp
circle rad 0.05 at Here
defup right; line down; line down left; line up
box
A: copy "/dev/null"
.PE
text before
.PS
.B.is right; arrow
circle rad 0.05 at (B.x, B.y + 1)
line right 1 then down 0.5 then
line up right; line down; line down left; line up
print int(-3.7)
.PE
