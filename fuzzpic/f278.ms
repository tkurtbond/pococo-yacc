text before
.PS
circle rad 0.2; move; ellipse wid 1 ht 0.4 "x
end
print -2 last circle .se
define pair X box $1; circleox
bo(0)
circle
.PE
text before
.PS
print circle
box sprintf("no args")
box
circle rad 0.05 at B.right; circle rad 0.05 at B.start; circle rad 0.05 at B.end
print sin(0)
leftove; ellipse wid 1 ht 0.4 "e"
print exp(1)
copy "../../test/pic/lex/data.txt" thru d
box
define a {b}
copy thru { line $1 } until "end"
e()
.PE
