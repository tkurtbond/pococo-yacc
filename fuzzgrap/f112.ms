text before
.G1
copy "400mpairs.d"
box(3,.2, 3.7, 6.5, 9.5, 19.9,
frame invis bot solid
coordine from $1, $2 to $1+1, $2
labe
frame ht 2 wid 2
.G2
text before
.G1
	 3 3
define m { $1 $99 $100 $101 }
frame invis ht 4 wid 3 bot solid
for tx = 0 to 1 by .05 do {
coord x 1894, 1994 y 42, 56
grid left do$2
x = 2
line arrow circle frame tick ticks grid gridline gridlines g
.G2
