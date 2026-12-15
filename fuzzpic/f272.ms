text before
.PS
print 1/3
#<->O<->#
box
move down 1.$1 X
reset; box
copy thru 
print 1 <= 1
arrow
textht = 0.3; textwid = 1; "t"
move down; arc cc 3 to 1 do { print i }
box sprintf("%.3f", 3.14159)
.PE
