text before
.G1
16, 7
frame invis wid 4 ht 2.5 bot3 ns timing offset
coord x 1,1000 y 0.01,10 lo
label top "$log sub 2$ Population"
	bestsofar = min(bestsofar,$2)
label left "Number of States" left .1
define square {($1) * ($1)}
coord x 0,100 y 0,100
coord
	bullet at xc,y1
boxwidth = .3
define stop {
.G2
