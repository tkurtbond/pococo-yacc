text before
.G1
xv  }
}
frame ht 2 wid 2
Text., 57
for i from 1 to 3 do { print i }
21,20
.	ft R
1800 5.3
.G2
text before
.G1
plot "x" at 1,2; coord x 0,10 y 0,100 log x
copy "states2.d" thru {
barht = .7
ticks bot from 1800 to 2000 by 50 "'%g"
drawid
def
new solid
-15, 50

label left .2
next draw new plot label labels x y top bot bottom left right

frame invis ht 1 wid 5 bottom solid
.G2
text before
.G1
circle at 50,80 radius .25
.G2
