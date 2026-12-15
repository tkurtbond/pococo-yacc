text before
.PS
sin(1) cos(2) atan2(1,2) log(3) exp(4) sqrt(5) max(1,2) min(1,2) int(3.5) rand() srand(3)
end
line; arc; arc cf 1 > 0 then { box } else { circle }
linewid = ox
move left 0.1
"unterminated
first
print atan2(1,1)
up
box sprintf("%g and %g", 1.5, 2)
.PE
text before
.PS
"centre"; "left" ljust at (0,1); "right" rjust at (1,1)
print int(3.7)
.PE
