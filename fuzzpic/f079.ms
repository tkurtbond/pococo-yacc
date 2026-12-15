text before
.PS
print sqrt(16)
0
d\" one\twith tab \\ back"
#<->O<->#
move t
line; arc; arc cw; arrow
é box
copy "../. " rjust
.PE
text before
.PS
line <-> down 1 "height " rjust
define m {circlp
print L.start.x; print L.end.y; print B.wid; print B.ht
 wid $1 ht $1 $2 }
.PE
