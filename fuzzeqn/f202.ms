text before
.EQ
lineup sum roman matrix back matrix size
.if \(ts\n(.z\(ts\(ts .ds #d nl
.EN.
text before
.EQ I
.nr 80 +\n(40
.if \n(.X>0 .do warn -mac -reg
.EN
text before
. EQ
roman "a\"b" .x
.EN "q" left include font col ]
.if \n(.X>0 .do warn \n(w.
.E rcol matrix ccol ] ~ .x ]
] lcol alpha dot ^ 	
.EN
text before
.EQ
.EN
.EQ
.EQ
.if \n(.j=0 .na
define x "{"
.ta \n(80u \n(81u \n(62u \n(82u \n(63u \n(83u 
.nr T
.EN
