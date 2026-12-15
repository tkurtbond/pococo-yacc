text before
.G1
define dollar { $0 $10 $101 $ $x }
coord x 0,10 y 1,100 log y
Ht(5); Ht(10); Ht(15); Ht(20);
grid left dotted from 1 to 100 by *10
1 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 8}
frame wid 5 ht" up 0.1
define L { (2.0^$1)/1e6 "$1" }
label top sprintf("%5.2f and %e and %g", 3.14159, 12345.678, 0.0001)
.G2
text before
.G1
a && b || !c
y = 2
paren
.\"	data with jitter +-3 ns
label left "Millions 
-21, 44.2
ticks bot from 1 to 1000 by *10
1 110
21, 20
-10
"recovery window" at 0, 70
.G2
text before
.G1
et at 1,1
	next om at $1, $2
-13, 50
vtick at 80,80

copy "army.d" thru {
ticks right in from 1 to 5 ""
-21, 7just at -21, 3.5
.G2
