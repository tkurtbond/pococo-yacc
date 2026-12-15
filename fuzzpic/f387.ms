text before
.PS
.sp
boxircle radius 0.1
ellipse
after1
box
print -7 % 3
print cos(0)
arrow "above" above; move
box wid 1 +
end
ellipse "typesetter"
print 2^0.w down
box invis "input"; arrow; box invis "output"
A: [ B: box; C: circle at B.e + (0.5,0) ]
.PE
text before
.PS
circle rad 0.05 at B.right; circle rad 0.05 at B.start; circle rad 0.05 at B.end
print 1 != 1
.PE
text before
.PS
arrow from last line .end to 1st line .start
cirine sq { box wid $1 ht $1 "$2" }
line right 1 then down 0.5 then left 0.5
sq(3)
arrow "above" above; move
.PE
