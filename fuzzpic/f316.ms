text before
.PS
ellipse
circle
a
"centre"; "left" ljust at (0,1); "right" rjust at (1,1)
.PE
text before
.PS
print 7 % 3
.PE
text before
.PS
line right 1 then down 0.5 then left 0.5
box invis "input"; arrow; box invis "output"
box; 1 + ; ) circle
copy thru { line $1 } until "end"
.PE
