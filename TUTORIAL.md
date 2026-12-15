# Matching a yacc grammar with poCoco/R: pic, eqn and grap

This tutorial shows how to turn a yacc grammar into a poCoco/R grammar
(an ATG) that parses the same language the same way. It also shows how
to prove it does. The examples are the grammars of Heirloom eqn
(`e.y`), pic (`picy.y`) and grap (`grap.y`). For each, I wrote an ATG
that reduces the same rules, in the same order, as bison does on
thousands of random sentences.

The three ATGs are in the directory this file is in:
`eqn/E.ATG`, `pic/Pic.ATG` and `grap/Grap.ATG`. Every snippet below is
quoted from them or from the upstream `.y` files. `COMPARISON.md`, in
the same directory, has the results.

The problem in one paragraph: yacc is LALR(1). It reads a whole
right-hand side before deciding which rule it has, tolerates left
recursion and ambiguity, and settles the ambiguity with precedence
declarations and default choices. poCoco/R is LL(1). It must decide
which alternative to take when it sees that alternative's first token,
can't use left recursion, and has no precedence declarations. So the
transformation has three jobs:

1. Remove left recursion.
2. Turn precedence and associativity into grammar structure.
3. Make every choice that yacc settles at the end of a rule decidable
   at its start, by left-factoring, lookahead or semantic state.

Then you check the result against bison.

---

## 0. Set up so you can compare

Do this before you change any rules. The whole method depends on
running bison's parser and yours on the same input and comparing what
they do.

### Name every token

yacc grammars mix named tokens (`OVER`, `PLACENAME`) with character
literals (`'{'`, `'+'`). Give each literal a name in the ATG's
`TOKENS` section (`conv.py` does this):

```
TOKENS
  LINEUP
  OVER
  ...
  FROM_
  TO_
```

A token name that is a Cocol keyword (`FROM`, `TO`, `IF`) gets a
trailing `_`. Then both parsers can read the same input: one token
name per line.

### Make every action print its rule's label

Number each yacc rule `lhs.k`: the k-th alternative of `lhs`, counting
from 1. A mid-rule action is `lhs.k.m`. `ytool.py rules G.y` lists
them. In the ATG, every action prints the label of the yacc rule bison
would reduce at that point:

```
  Box2 = Box3 { OVER Box3 (. P("box.1") .) }.
```

`ytool.py trace G.y OUT.y` writes a copy of the yacc grammar whose
actions print the same labels, and whose `yylex` reads token names.
Bison turns that into `ytrace`. If the two parsers print the same
labels in the same order on a sentence, they built the same parse tree
in the same order.

The labels are only scaffolding. Once the grammar matches, you replace
each `P("…")` with the real action from the `.y`.

---

## 1. Remove left recursion

Left recursion in yacc is usually a list. In poCoco/R it becomes a
`{ }` loop, with the action for the recursive rule inside the loop.

eqn's top level, `e.y`:

```
eqn	: box
	| eqn box	{ eqnbox($1, $2, 0); }
	| eqn lineupbox	{ eqnbox($1, $2, 1); }
	| LINEUP	{ lineup(0); }
	;
lineupbox: LINEUP box	{ $$ = $2; lineup(1); }
```

`E.ATG`:

```
  Eqn =
    ( Box1 | LINEUP (. P("eqn.4") .) )
    { Box1 (. P("eqn.2") .)
    | LINEUP Box1 (. P("lineupbox.1"); P("eqn.3") .)
    }.
```

- The non-recursive alternatives (`box`, `LINEUP`) start the
  production.
- The recursive ones (`eqn box`, `eqn lineupbox`) become the loop.
- `lineupbox` was a nonterminal only so yacc could hang an action on
  it. Here it is inlined, and both labels are printed in bison's
  order: `lineupbox` is reduced first, then `eqn.3`.

pic's `last` and grap's `statlist` are the same pattern:

```
last:	  last LAST		{ $$ = $1 + 1; }
	| NTH LAST		{ $$ = $1; }
	| LAST			{ $$ = 1; }
```
```
  Last = LAST              (. P("last.3") .)
    { LAST                 (. P("last.1") .) }.
```

---

## 2. Precedence becomes a chain of nonterminals

yacc lets you write expressions as one ambiguous nonterminal and
settle it with `%left`, `%right` and `%nonassoc`. grap's
declarations (pic's are the same, with `OROR`, `ANDAND` and `NEQ`):

```
%right	<f>	'='
%left	<f>	OR
%left	<f>	AND
%nonassoc <f>	GT LT LE GE EQ NE
%left	<f>	'+' '-'
%left	<f>	'*' '/' '%'
%right	<f>	UMINUS NOT
%right	<f>	'^'
```

In poCoco/R, each level becomes a nonterminal whose operands are the
next level up. The lowest precedence comes first:

```
  Expr = AndE OrTail.
  AndE = RelE AndTail.
  RelE = SumE RelTail.
  SumE = TermE SumTail.
  TermE = UnE TermTail.
  UnE
  = MINUS UnE              (. P("expr.10") .)
  | PLUS UnE               (. P("expr.11") .)
  | NOT UnE                (. P("expr.32") .)
  | Fac PowTail.

  OrTail = { OR AndE       (. P("expr.31") .) }.
  AndTail = { AND RelE     (. P("expr.30") .) }.
  SumTail =
    { PLUS TermE           (. P("expr.5") .)
    | MINUS TermE          (. P("expr.6") .)
    }.
  TermTail =
    { STAR UnE             (. P("expr.7") .)
    | SLASH UnE            (. P("expr.8") .)
    | PERCENT UnE          (. P("expr.9") .)
    }.
  PowTail = [ CARET UnE    (. P("expr.15") .) ].
```

Associativity decides the shape of each level:

- **`%left` becomes a loop.** `{ PLUS TermE }` reduces `a - b` before
  it reads `+ c`. That is left associativity, and the action order
  matches bison's.
- **`%right` becomes recursion on the right.** `PowTail = [ CARET UnE ]`,
  where `UnE` ends in `Fac PowTail` again. So `a ^ b ^ c` is
  `a ^ (b ^ c)`, and the inner action is printed first, as in bison.
- **A prefix operator's operand is the level of its `%prec`.** grap's
  `'-' expr %prec UMINUS` binds tighter than `*` but looser than `^`.
  So `UnE = MINUS UnE`, and `UnE` reaches `^` through `Fac PowTail`:
  `-a^b` is `-(a^b)`, and `-a*b` is `(-a)*b`.

The "tails" are separate productions on purpose. Section 7 resumes an
expression in the middle, after its first primary has already been
parsed as something else. It needs every level's tail on its own:

```
  FullTail = PowTail TermTail SumTail RelTail AndTail OrTail.
```

### `%nonassoc`: optional once, plus a check

`%nonassoc` makes `a < b < c` a syntax error. A level that may appear
at most once is `[ ]`. But `RelE = SumE RelTail` followed by another
relational operator would just stop. The next token would end up as a
syntax error somewhere else, or, in pic, be accepted by a rule that
legitimately follows an expression. So the grammar checks for it and
reports the error where bison does:

```
  RelTail =
    [ GT SumE              (. NoRel; P("expr.24") .)
    | LT SumE              (. NoRel; P("expr.25") .)
    ...
    ].
```
```
  (* the relational operators are %nonassoc: a second one is an error *)
  PROCEDURE NoRel;
    VAR k: INTEGER;
  BEGIN
    k := la.kind;
    IF (k = GTSym) OR (k = LTSym) OR (k = LESym) OR (k = GESym)
       OR (k = EQSym) OR (k = NESym) THEN SemErr("nonassociative")
    END
  END NoRel;
```

pic needed this. The first version accepted `a > b < c`, and the
invalid-sentence comparison caught it.

---

## 3. One ambiguous nonterminal with `%prec`: eqn's boxes

eqn writes almost everything as `box`, and settles it with
precedence:

```
%right	FROM TO
%left	OVER SQRT
%right	SUP SUB
%right	SIZE FONT ROMAN ITALIC BOLD FAT
%right	UP DOWN BACK FWD
%left	LEFT RIGHT
%right	DOT DOTDOT HAT TILDE BAR UNDER VEC DYAD
```
```
box	: box OVER box	{ boverb($1, $3); }
	| MARK box	{ mark($2); }
	| size box	%prec SIZE	{ size($1, $2); }
	| FAT box	{ fatbox($2); }
	| SQRT box	{ sqrt($2); }
	| box sub box sbox	%prec SUB	{ shift2($1, $3, $4); }
	| box sub box		%prec SUB	{ bshiftb($1, $2, $3); }
	| box sup box		%prec SUP	{ bshiftb($1, $2, $3); }
	| box from box tbox	%prec FROM	{ fromto($1, $3, $4); fromflg=0; }
	| box to box	%prec TO	{ fromto($1, 0, $3); }
	| box diacrit	{ diacrit($1, $2); }
	| up box	%prec UP	{ move(UP, $1, $2); }
	...
```

The method is the same as for expressions. There is one nonterminal
per binary or postfix level, lowest first:

| Level | yacc | ATG |
|---|---|---|
| `from`, `to` (`%right`) | `box from box tbox`, `box to box` | `Box1 = Box2 [ From FromOp TBox \| To Box1 ]` |
| `over` (`%left`) | `box OVER box` | `Box2 = Box3 { OVER Box3 }` |
| `sub`, `sup` (`%right`) | `box sub box sbox`, … | `Box3 = Box4 [ Sub SubOp … \| Sup Box3 ]` |
| diacritics (postfix, highest) | `box diacrit` | `Box4 = Prim { Diacrit }` |

The prefix operators are the interesting part. Each one's operand is
the level that its rule's precedence lets it take. Anything looser
ends the operand:

```
  Prim =
      MARK Box1 (. P("box.2") .)
    | Size Box4 (. P("box.3") .)
    | Font Box4 (. P("box.4") .)
    | FAT Box4 (. P("box.5") .)
    | SQRT Box3 (. P("box.6") .)
    ...
    | Fwd Box4 (. P("box.23") .)
    | Up Box4 (. P("box.24") .)
```

- `size`, `font`, `fat` and `up`/`down`/`back`/`fwd` are tighter than
  `sub`. So `size 12 x sub 1` is `(size 12 x) sub 1`, and the operand
  is `Box4`. That still includes diacritics, which are tighter still.
- `sqrt` has `over`'s precedence, and `%left`. So `sqrt a over b` is
  `(sqrt a) over b`, but `sqrt a sub b` is `sqrt (a sub b)`, and the
  operand is `Box3`.
- `MARK` has no precedence, so bison's conflicts on it resolve to
  shift. The operand takes everything it can: `Box1`.

To find an operand's level, look up the rule's precedence (its `%prec`,
or else its last token's). Then find the first binary or postfix level
that is looser than it. The operand is the nonterminal just above that
level. If the precedences are equal, `%left` stops the operand and
`%right` continues it. With no precedence at all, bison shifts, so the
operand continues.

---

## 4. Dangling constructs: split the nonterminal

eqn has two "dangling else" problems:

- `a sub b sup c` is one box with both a subscript and a superscript
  (`box sub box sbox`, `sbox: sup box`), not `a sub (b sup c)`.
- `a from b to c` gives the `to` part to the `from` (`box from box tbox`).

Here is how bison settles them. In `a sub b`, when it sees `sup` after
`b`, it has a shift/reduce conflict. It can shift `sup` into the inner
`b` (`b sup c`), or reduce `b` and let `sup` become the `sbox`. The
precedences make it reduce, so the `sup` goes to the outer `sub`.

poCoco/R's greedy choice would take the inner reading. The fix is a
separate nonterminal for the operand of `sub`: a `Box3` that can't
take a `sup` of its own.

```
  Box3 = Box4
    [ Sub SubOp ( Sup Box3 (. P("sbox.1"); P("box.11") .) | (. P("box.12") .) )
    | Sup Box3 (. P("box.13") .)
    ].
  SubOp = Box4
    [ Sub SubOp ( Sup Box3 (. P("sbox.1"); P("box.11") .) | (. P("box.12") .) ) ].
```

`SubOp` is `Box3` without the `| Sup Box3` alternative. A nested `sub`
can still have its own `sup` (`a sub b sub c sup d` is
`a sub (b sub c sup d)`, as in bison). But a bare operand leaves the
`sup` to the `sub` that is waiting for it. `from` and `to` work the same
way, with `FromOp` and `TBox`:

```
  Box1 = Box2
    [ From FromOp TBox (. P("box.20") .)
    | To Box1 (. P("box.21") .)
    ].
  FromOp = Box2 [ From FromOp TBox (. P("box.20") .) ].
  TBox = ( To Box1 (. P("tbox.1") .) | (. P("tbox.2") .) ).
```

`TBox`'s empty alternative is the yacc rule `tbox: /*empty*/ %prec FROM`,
and it prints that rule's label (section 8). The integral rules
(`int sub box sbox`, …) are handled by repeating the same structure
inside `Prim`'s `Int` alternative.

In general, when bison reduces a conflict that poCoco/R would shift,
look for the inner nonterminal that must not take the token. Give it a
copy that leaves that alternative out.

---

## 5. Shift/reduce conflicts that shift: accept the LL1 warning

Most yacc conflicts are settled by shifting, the default. In poCoco/R,
`[ ]` and `{ }` are greedy. If the lookahead can start the optional
part, the parser enters it, even when the token could also follow. So
**a conflict that yacc resolves by shifting needs no change.** poCoco/R
reports it as an LL1 warning, and the warning is harmless.

| | bison conflicts | LL1 warnings |
|---|---|---|
| grap | 47 shift/reduce | 35 |
| eqn | 85 shift/reduce, 71 reduce/reduce | 55 |
| pic | 208 shift/reduce | 233 |

grap matched bison on its first run: all 47 of its conflicts resolve to
shift. Its header comment says so:

```
(* grap's grammar (Heirloom grap/grap.y) as LL(1), on named tokens. Each
   action prints the label of the grap.y rule bison would reduce there.
   All 47 of bison's conflicts resolve to shift, which is Coco's greedy
   choice. *)
```

The warnings still need reading. For each one, check that the greedy
choice is the one bison makes, using `t.output` (`bison -v`). They are
of three kinds:

- "X is start of several alternatives": poCoco/R takes the first
  listed alternative that matches, so order matters.
- "X is start & successor of deletable structure": the greedy `[ ]`/`{ }`
  case above.
- "deletable": an alternative that can be empty where another can't.

The counts aren't comparable one for one. One yacc conflict can turn
into several warnings, and the other way round.

A reduce/reduce conflict is settled by yacc in favour of the rule
listed first. Each one needs a look at which reading wins. In eqn,
the splitting in sections 3 and 4 covers them.

---

## 6. Different alternatives, the same start: left-factor

LL(1) must choose an alternative from its first token. yacc doesn't
have to choose until the end of the rule. When two alternatives start
the same way, write the common part once and branch after it. These
are pic's `picture` rules for labels:

```
	| PLACENAME ':' picture		{ y.o=$3; makevar($1,PLACENAME,y); $$ = $3; }
	| PLACENAME ':' ST picture	{ y.o=$4; makevar($1,PLACENAME,y); $$ = $4; }
	| PLACENAME ':' position	{ ... }
```

They become `PLACENAME COLON LabelRest`, and `LabelRest` makes the
choice after the colon:

```
  LabelRest                  (. VAR k: INTEGER; .)
  = ST ( Picture           (. P("picture.4") .)
         |                   (. P("picture.3") .)
         )
  | IF (NextIs(PLACENAMESym, COLONSym)) Picture (. P("picture.3") .)
  ...
```

grap's `line` and `circle`, and eqn's `Left` and `Right`, are small
cases of the same thing.

---

## 7. Left-factoring across nonterminals: pic's places, expressions and positions

This is the hardest part of pic, and the technique carries over to
any grammar where several nonterminals share long prefixes. In
`picy.y`, a **place**, an **expression** and a **position** can all
start with the same tokens:

```
position:
	  place
	| '(' position ')'
	| expr ',' expr
	| position '+' expr ',' expr
	| position '+' place
	| '(' place ',' place ')'
	| expr LT position ',' position GT
	| expr BETWEEN position AND position
	;
place:
	  PLACENAME
	| PLACENAME CORNER
	| last type
	| blockname
	...
expr:	...
	| place DOTX
	| expr GT expr
	| expr LT expr
	...
```

`A.x` is an expression, `A` is a place, and `A + 1, 2` is a position.
`(A)` is a position, `(1)` is an expression, and `(A, B)` is a
position. `1 < A, B >` is a position between two others, while
`1 < 2` is a comparison. bison follows all of these readings in
parallel until a token decides. An LL(1) parser can't.

The answer is to parse the common prefix once, and **return what it
turned out to be**. pic's productions take a `VAR k` that comes back
as `PLACE`, `EXPR` or `POS`:

```
  CONST PLACE = 0; EXPR = 1; POS = 2;
```
```
  (* a place, or an expression begun by one: k says which *)
  PlaceOrExpr<VAR k: INTEGER>
  = PLACENAME
    ( CORNER               (. P("place.2") .)
      OptDot<k>
    | PERIOD
      ( PLACENAME          (. P("blockname.3") .)
        [ CORNER           (. P("place.12") .) ]
        OptDot<k>
      | VARNAME            (. P("expr.17"); k := EXPR .)
      )
    |                        (. P("place.1") .)
      OptDot<k>
    )
  ...
  OptDot<VAR k: INTEGER>
  = DotSfx                   (. k := EXPR .)
  |                          (. k := PLACE .).
```

Then each caller continues according to `k`. A position starts like
this:

```
  PosStart<VAR k: INTEGER>
  = PlaceOrExpr<k> PosFromPrim<k>
  | LPAREN PosParen<TRUE, k>
  | SumE                     (. k := EXPR .)
    PosAfterSum<k>.

  PosFromPrim<VAR k: INTEGER>
  = IF (k = EXPR) PowTail TermTail SumTail PosAfterSum<k>
  | PosSuffix<k>.
```

If the prefix turned out to be an expression (`A.x`), the parser
**resumes the expression** after its first primary. This is why the
operator levels in section 2 have separate tail productions:
`PowTail TermTail SumTail` continues `A.x * 2 + 1` from where
`PlaceOrExpr` stopped. `FullTail` resumes all the way up to `||`.

The labels make this safe to check. The actions inside `PlaceOrExpr`
print `place.1`, `expr.12` and so on, in the order bison reduces them.
That is possible because each label is printed only once the kind is
known (`OptDot` prints `expr.12` only on seeing `.x`). The comparison
with bison then proves that the resumed expression reduces in the
right order.

Where a caller needs a particular kind, it checks `k` and reports the
error that bison would have reported:

```
  Fac ...
  | PlaceOrExpr<k>           (. IF k # EXPR THEN SemErr("expression expected") END .).
```

The same idea, smaller, appears in grap. There, `PointOrRange<toOK, r>`
parses `optname expr , expr` and also `coord`'s `optname expr to expr`,
and returns in `r` which one it found. Callers check `r` the same way.

Expect this to be the bulk of the work: about 230 of `Pic.ATG`'s 565
lines are the places, positions and their resumptions. It is also
where the invalid-sentence comparison earns its keep.

---

## 8. When one token isn't enough: resolvers

poCoco/R's `IF (…)` resolvers choose an alternative with an Oberon
condition. There are two kinds.

**More lookahead.** After `PLACENAME :`, the label may be followed by
another label (`B: C: box`), by an assignment, or by a picture or
position that also begins with `PLACENAME` or `VARNAME`. The second
token decides. `scanner.Peek` reads past the lookahead without
consuming it:

```
  PROCEDURE NextIs(a, b: INTEGER): BOOLEAN;
    VAR x: PicS.Token;
  BEGIN
    scanner.ResetPeek; x := scanner.Peek();
    RETURN (la.kind = a) & (x.kind = b)
  END NextIs;
```
```
  | IF (NextIs(PLACENAMESym, COLONSym)) Picture (. P("picture.3") .)
  | IF (NextIs(VARNAMESym, ASSIGNSym)) Asgn
```

**Semantic state.** In section 7, the choice depends on what has
already been parsed, not on what comes next:

```
  | IF ((k2 = EXPR) & (la.kind = BETWEENSym)) BETWEEN Pos AND Pos (. P("position.12") .)
```

Write resolvers in terms of token kinds (`PLACENAMESym`), not token
text: the token-name scanner and the real lexer agree on kinds, but
not on text. `fixres.py` converted pic's early resolvers.

Before adding a resolver, see whether left-factoring removes the need
for it. Each resolver is a place where poCoco/R can no longer check
the grammar for you.

---

## 9. Empty rules, default `$$`, and mid-rule actions

**An empty yacc rule with an action is an empty alternative with that
action.** This is how its label gets printed at the right moment.
The alternative can be listed last, or first when that helps:

```
optop:	  '+'	{ $$ = '+'; }
	...
	| /* empty */	{ $$ = 0; }
```
```
  Optop
  = PLUS (. P("optop.1") .) | MINUS (. P("optop.2") .)
  | STAR (. P("optop.3") .) | SLASH (. P("optop.4") .)
  | (. P("optop.5") .).
```

grap has `OptName`, `OptDesc`, `OptString` and `SAttrList` like this,
and eqn has `Right` and `TBox`.

Watch for empty rules that bison never reduces in a given place.
grap's `statlist` starts with a bare `ST`, so a first empty statement
is the shift of `ST`, not a reduced empty `stat`:

```
  (* A first empty statement is the shift of ST alone (statlist.1). *)
  StatList
  = ( ST | Stat ST       (. P("statlist.2") .)
    )
    { [ Stat ] ST          (. P("statlist.3") .)
    }.
```

Similarly, grap's `sattrlist` can be empty, but it is reduced empty
only when there is no attribute at all:

```
  (* an attribute list begins with its first attribute, not empty *)
  SAttrList = StringAttr { StringAttr } | (. P("sattrlist.3") .).
```

**Rules with no action** (`$$ = $1`, the default) print nothing, in
either parser. In the ATG they become plain references, such as
`| Pbox` or `Text = CONTIG | QTEXT.`

**A mid-rule action** goes where it stands in the yacc rule. pic's
`lbracket piclist ']' { $<o>$=rightthing($1,']'); } attrlist`:

```
  | LBRACK                 (. P("lbracket.1") .)
    PicList RBRACK         (. P("prim.11.1") .)
    AttrList                 (. P("prim.11") .).
```

A nonterminal that exists only to carry an action on one token
(`leftbrace: '{' { … }`, `lbracket`, `from: FROM`, `sub: SUB`) can stay
a nonterminal (`From = FROM_ (. P("from.1") .).`) or be inlined
(`LBRACE (. P("leftbrace.1") .)`).

---

## 10. When actions run: match bison's default reductions

bison reduces a rule without reading another token if its state has
only one thing to do (a default reduction). poCoco/R always has one
token of lookahead, `la`. An action written after a production's last
token therefore runs after the next token has been scanned.

Usually that doesn't matter. It does when the action changes what the
lexer will read. pic's and grap's `for` and `if` push their bodies
back into the input:

```
for:	  FOR name FROM expr TO expr BY optop expr DOSTR
		{ forloop($2, $4, $6, $8, $9, $10); }
if:	  IF if_expr THENSTR ELSESTR	{ ifstat($2, $3, $4); }
```

If `forloop` ran after the token following `DOSTR` had been scanned,
that token would come from the text after the loop instead of from
the loop body. The fix is to run the action **while the last token is
still the lookahead**, by writing it before that token:

```
  (* The action runs before DOSTR is taken, so before the token after
     it is read, as bison's default reduction does: forloop pushes the
     body back into the input. *)
  For                        (. VAR f: INTEGER; .)
  = FOR VARNAME          (. P("name.1") .)
    ( FROM_                 (. f := 1 .)
    | ASSIGN               (. f := 3 .)
    ) Expr TO_ Expr
    ( BY Optop Expr        (. PS("for.", TRUE, f, 0) .)
      DOSTR
    |                        (. PS("for.", TRUE, f + 1, 0) .)
      DOSTR
    ).
  If = IF_ IfExpr THENSTR
    ( (. P("if.1") .) ELSESTR
    |                        (. P("if.2") .)
    ).
```

In the real parser, the action takes its text from `la`, the `DOSTR`
or `ELSESTR` token not yet consumed. An `if` without `else` needs
nothing: bison also reads the next token, to see whether it is
`ELSESTR`, before it reduces.

`timing.py` checks this. For each valid sentence it finds the token
after which each parser prints `for.*` and `if.*`, and requires them
to be the same: 145 in pic and 62 in grap. Find every action in your
grammar that touches the lexer (macro definitions, `copy`, file
inclusion, start-condition changes) and treat it the same way.

---

## 11. What not to try to match

- **Error recovery.** yacc's `error` token and poCoco/R's SYNC/WEAK
  recover in different ways. eqn's `stuff: error` only reports the
  error, and pic and grap give up the picture. That is easy to
  copy: report the error and skip to the end of the unit. Compare
  where the first error is reported, not what happens after it.
- **Actions before an error.** On an invalid sentence, bison may make a
  few default reductions before it notices the error. poCoco/R notices
  at the token itself. So compare the error position, not the labels
  printed before it.
- **Exact timing of every action.** Section 10 matters only for actions
  with side effects on the input. Elsewhere, an action one token later
  is the same action.
- **`$$` and value types.** The ATG passes values in attributes and
  `VAR` parameters. Port them when the real actions go in; the labels
  don't need them.

---

## 12. Proving it: the comparison loop

The transformations above are easy to get almost right. The difference
between "almost" and "exactly" is found by testing, not by reading.

1. **Generate sentences from the yacc grammar.**
   `ytool.py gen G.y N SEED OUTDIR` writes N random sentences of token
   names. About half are valid, made by expanding the grammar at
   random. The rest are mutated, and most of those are invalid. I used
   2000 per language.
2. **Build both parsers on token names.** `ytool.py trace` and bison
   give `ytrace`. `build.sh X dir` runs pococo, `mkscan.py` (a scanner
   that reads token names) and `inst.py` (prints each token as it is
   read), and compiles `ctrace`.
3. **Compare.** `cmp.py dir` runs both parsers on every sentence. For a
   valid sentence it requires identical label sequences. For an
   invalid one it requires the error at the same token.
4. **Check timing.** `timing.py dir` checks that the lexer-affecting
   actions run at the same token, as in section 10.
5. **Read the differences, fix the ATG, repeat.** A wrong label order
   usually means a precedence level in the wrong place, or a greedy
   choice that bison doesn't make. A missing error usually means a
   `%nonassoc` or a resolver that is too permissive.

Final results:

| | Valid: same labels | Invalid: error at the same token |
|---|---|---|
| eqn | 1724 / 1724 | 276 / 276 |
| pic | 1470 / 1470 | 530 / 530 |
| grap | 1575 / 1575 | 425 / 425 |

Random sentences find the common cases quickly. For the rare
combinations, also write sentences by hand from `t.output`'s conflict
states: each state names the tokens where bison chose.

---

## 13. The lexer: hand-written, behind the generated parser's interface

poCoco/R's generated scanner can't express these lexers. They use
flex start conditions, `^` rules, pushing text back (macros, `for`
bodies, `copy thru`), and tokens that read up to a delimiter. You don't
need the generated scanner, though. The parser only needs a module
with the scanner's interface: a `Scanner` type with `Scan`, `Peek`
and `ResetPeek` methods, the `Token` type, and the `…Sym` constants.

`mkscan.py X dir ATG [PART]` writes that module, `XS.Mod`, from a frame
(`lib/Frame.txt`):

- It takes the token kinds from the ATG's `TOKENS` section, so the
  parser and the scanner always agree.
- Without a PART file, the scanner reads token names. That is the
  build the sentence tests use.
- With a PART file (`PicLex.part`, `GrapLex.part`, `ELex.part`), it
  splices in hand-written sections: `%WHAT`, `%IMPORTS`, `%CONSTS`,
  `%TYPES`, `%VARS`, `%BODY`, `%INIT`.

So **one ATG is built twice**: `pic/` with the token-name scanner and
`pic-lex/` with the real lexer (likewise grap and eqn). A grammar
change is tested against bison and against real documents without
editing two copies. `mkgraplex.sh` and `mkeqnlex.sh` rebuild the lexer
builds.

The lexers were checked the same way as the grammars, against the
original. The C oracles in `oracle/` are the upstream lexers with
`yyparse` replaced by a loop that dumps tokens. On every test file
where the C doesn't crash, and on 400 fuzz files per language, the
hand-written lexers give the same tokens, and the same syntax errors
through the ATG. `COMPARISON.md` has the details.

One warning for anyone repeating this: the pic and grap oracles, like
the real programs, run `sh` commands. Keep `sh` lines out of generated
input, or use an oracle with `sh` disabled (`oracle/graplex-nosh`).

---

## Checklist

1. Name every token. Label every yacc rule, and make every action
   print its label.
2. Build bison's tracing parser and a random-sentence generator before
   you change anything.
3. Turn left-recursive lists into `{ }`.
4. Turn each precedence level into a nonterminal: `%left` becomes a
   loop, `%right` becomes right recursion, `%nonassoc` becomes `[ ]`
   plus a check.
5. Give each prefix operator the operand level its precedence implies.
6. For each conflict bison settles by reducing, split out a nonterminal
   that can't take the token.
7. Accept LL1 warnings where bison shifts, after checking each one.
8. Left-factor shared prefixes. Where whole nonterminals share them,
   parse the prefix once, return its kind, and resume with "tail"
   productions.
9. Use resolvers (`Peek`, or semantic state) only where factoring
   can't help.
10. Give empty rules empty alternatives carrying their actions. Place
    mid-rule actions where they stand.
11. Move lexer-affecting actions before the rule's last token.
12. Compare on thousands of sentences until there are no differences,
    and check action timing.
13. Put the real lexer behind the scanner interface, build the same
    ATG with it, and compare tokens against the original program.
14. Only then replace the labels with the real actions.
