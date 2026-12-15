text before
.PS
for i = -1 to -16 by *2 do { print i }
box
rec(2)
.ft B
	.vs 2
"a \"quoted\" one\twith tab \\ back"
[ ME: box; ) ]
box
.PE
text before
.PS
af)

print -7 % 3
.PE
text before
.PS
box sprintf("%5.1e|", 12345)
print -2 ^ 2
y 2^0.5
x
thru: 1
box; move; box box $1; circle $2 X
define a {b}
end
x
0.5 
arrow "on top of"; 25
  w
x == y; x != y; x >= y; x <= y; x && y; x || y; !x; x += 1; x -= 1; x *= 2; x /= 2; x %= 3; 2^3
x = 1} until "end"
.PE
