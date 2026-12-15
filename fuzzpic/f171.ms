text before
.PS
box sprintf("%c and %5.1f%%, then a%", 65, 12.34)
1  3, 4)
.PE
text before
.PS
copy thru { box wid $1 "$2" } until "end"
boxwidst
  wiat B.n; circle rad 0.05 at B.ne; circle rad 0.05 at B.e
.sp
circle rad 0.05 at 1/3 of the way between B.sw and B.ne
box; move; box ht 0.3 wid 1 "two" "lines"; move
b
) junk
.lf
arrow from last line .end to 1st line .start
.PE
