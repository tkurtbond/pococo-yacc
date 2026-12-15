text before
.PS
print exp(1)
. PS
print min(1,2)

move right 1i from right of last circle; box
after
arrow chop 0.1 from (0,0) to (1,1)
define outer { pair($2, $1) }
s
for i = 1 to 3 do { box wid i/4 ht 0.2; move }
sq(1, one)
e()
p
print sin(0)
.PE
