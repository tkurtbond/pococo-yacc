# pic, eqn and grap: poCoco/R grammars compared with poroff

This study asks how close poCoco/R can come to the yacc grammars and
lex lexers of Heirloom pic, eqn and grap. It compares two Oberon-2
versions of each language's front end:

- **Mine**, in this directory: a hand-written LL(1) grammar for each
  language (an ATG) that poCoco/R turns into a parser, with a
  hand-written lexer behind it.
- **poroff's**: bison's and flex's own tables,
  run by Oberon ports of bison's and flex's skeletons.

Both are checked against the upstream C programs. poroff was only read
for this work, never changed, and nothing here belongs in the
pococo-r repository.

## Summary

- **Grammars.** My three grammars reduce the same yacc rules, in the
  same order, as bison on every random sentence tried: 2000 per
  language, between a seventh and a quarter of them invalid. On the invalid ones, both
  report the error at the same token.
- **Lexers.** My lexers give the same tokens as the C programs on
  every one of the 1,200 fuzz files, and on every test file where the
  C program doesn't crash.
- **poroff** differs from the C only where its authors chose to: its
  warnings don't stop the run, high bytes and UTF-8 are handled
  differently, a missing final newline is supplied, and a few fixed
  limits are gone. My lexers follow the C there instead.
- **Making mine behave like poroff** would mean changing only the
  lexers. None of poroff's differences touch the grammars.

## 1. How each is built

### poroff: the original tables, run in Oberon

| Part | pic | grap | eqn |
|---|---|---|---|
| Parser tables (from the .y by bison, through `tools/mk*tables`) | PicTables, 841 lines | GrapTables, 772 | EqnTables, 431 |
| Parser driver (shared) | RoffLalr, 210 lines: bison 3.8.2's `yacc.c` | same | same |
| Rule actions | PicParse, 280 | GrapParse, 291 | EqnParse, 181 |
| Lexer tables (from the .l by flex) | PicLexTables, 655 | GrapLexTables, 426 | none: `lex.c` is C by hand |
| Lexer driver (shared) | RoffFlex, 386: flex 2.6.4's skeleton | same | none |
| Lexer rule actions | PicLex, 396 | GrapLex, 366 | EqnLex, 512 |
| Input layer: macros, `for`, `if`, `copy`, `sh` | PicInput, 881 | GrapInput, 854 | EqnIo, 483 |

The tables come straight from `picy.y`, `grap.y`, `e.y`, `picl.l` and
`grapl.l`. Bison settles every conflict, flex picks every match, and
the drivers copy the C skeletons. So poroff matches upstream by
construction, down to when each action runs and how errors are
recovered. The grammar itself is still the yacc file; the Oberon
source has only tables in it.

### Mine: LL(1) grammars and hand-written lexers

| Part | pic | grap | eqn |
|---|---|---|---|
| Grammar (ATG) | `pic/Pic.ATG`, 565 lines | `grap/Grap.ATG`, 394 | `eqn/E.ATG`, 159 |
| Upstream grammar, for comparison | `picy.y`, 345 lines | `grap.y`, 410 | `e.y`, 215 |
| Lexer and input (mkscan.py PART file) | `pic-lex/PicLex.part`, 952 | `grap-lex/GrapLex.part`, 810 | `eqn-lex/ELex.part`, 417 |

- **Grammars.** Each `.y` is rewritten by hand as LL(1) EBNF. poCoco/R
  generates a recursive-descent parser from it. Each action prints the
  label of the yacc rule bison would reduce at that point (`box.11`,
  `expr.20`): these are examples of the grammars, not working
  programs.
- **Lexers.** pic and grap copy flex's behaviour by hand: the longest
  match, backing up, `^` rules at the start of a line, and giving back
  read-ahead. eqn ports `lex.c` and `io.c`. Each lexer reads a whole
  troff document and handles macros, `define`, the bodies of `do`,
  `then` and `else`, and `copy thru`. It doesn't run `for`, `if`,
  `copy "file"` or `sh`: those belong to the actions, which these
  examples don't have.
- **One grammar, two builds.** Each ATG is built twice from the same
  file. One build (`pic/`, `grap/`, `eqn/`) reads token names, for the
  sentence tests against bison. The other (`pic-lex/`, `grap-lex/`,
  `eqn-lex/`) uses the hand-written lexer, for the tests against the C
  programs.

### What the two approaches give you

| | poroff (generated tables) | Mine (poCoco/R) |
|---|---|---|
| Fidelity to bison | Exact by construction | Has to be earned rule by rule, and tested |
| Conflicts | Settled silently by bison | Each one settled by hand: greedy LL1 choices, resolvers, split nonterminals |
| When actions run | bison's default reductions | One token later unless the action is moved (see below) |
| Error recovery | bison's `error` rules | poCoco/R's SYNC/WEAK. The same only where the language just reports the error and gives up |
| Readable grammar in Oberon | No: tables, and the .y kept beside them | Yes: the ATG is the grammar |
| Changing the language | Edit the .y, regenerate tables with bison | Edit the ATG, think about LL(1) again |
| Toolchain to rebuild | bison, flex and the table extractors | poCoco/R only |

## 2. When actions run

bison reduces a rule whose state has a single default reduction
without reading a token. poCoco/R always reads one token ahead, so an
action at the end of a production runs after the next token has
already been scanned. For most actions that doesn't matter. It does
for the ones that push text back into the input:

- pic's and grap's `for` (`forloop`) pushes the loop body back.
- `if` (`ifstat`) pushes back the `then` or `else` text.

If those ran one token late, the lexer would already have read past
the point where the text belongs. My grammars move these actions in
front of the token that ends the rule: before `DOSTR` for `for`, and
before `ELSE` for `if … else`. Then they run while that token is the
lookahead, which is when bison runs them. `timing.py` confirmed that
the `for` and `if` actions run at the same token as bison's in every
valid sentence: 145 in pic and 62 in grap. `if` without `else` needs
no change, because bison also reads a token to check for `else`.

The other actions still run up to one token later than bison's. eqn's
actions don't affect its lexer, so this doesn't matter there. In pic
and grap, real actions that touch lexer state (`define`, `copy`)
would need the same care.

## 3. Grammar results (token-name sentences)

`ytool.py` makes a bison parser from each `.y` whose actions print
their rule labels (`ytrace`). It also generates random valid sentences
and broken ones. `cmp.py` compares `ytrace` with the poCoco/R parser
(`ctrace`) on each sentence.

| | bison conflicts in the .y | LL1 warnings (gen.log) | Valid: same actions | Invalid: error at same token |
|---|---|---|---|---|
| eqn | 85 shift/reduce, 71 reduce/reduce | 55 | 1724 / 1724 | 276 / 276 |
| pic | 208 shift/reduce | 233 | 1470 / 1470 | 530 / 530 |
| grap | 47 shift/reduce | 35 | 1575 / 1575 | 425 / 425 |

- **grap** matched on the first run: all 47 of its conflicts resolve
  to shift, which is poCoco/R's greedy choice.
- **eqn** needed the dangling `sub … sup` and `from … to` cases split
  into their own nonterminals.
- **pic** needed `%nonassoc` relations enforced by a semantic check
  (`a > b < c` is an error), and a long left-factoring of places,
  expressions and positions.
- On invalid sentences, bison runs a few more default reductions
  before it reports the error; the comparison checks where the error
  is reported, not those extra actions.

## 4. Lexer results: C, mine and poroff

`cmp3.sh` runs three programs on each file, in the file's directory,
with a 5-second timeout:

- **C:** the upstream lexer with `yyparse` replaced by a token dump
  (`oracle/piclex`, `oracle/graplex`, `oracle/eqnlex`).
- **Mine:** `pic-lex/picdump`, `grap-lex/grapdump`, `eqn-lex/edump`.
- **poroff:** `poroff/porpic`, `poroff/porgrap`, `poroff/poreqn`.
  These are built from poroff's sources here, with a dumper in place
  of the parser. porpic and porgrap reuse poroff's PicDump and
  GrapDump. poreqn is a copy of EqnMain with a dump loop in place of
  `EqnParse.Parse`.

Each output is normalized to one `NAME value` line per token, followed
by the exit status. Then each file gets a class:

- **ALL:** all three are the same.
- **POR:** only poroff differs.
- **MINE:** only mine differs.
- **CONLY:** only the C differs.
- **BOTH:** each differs from the other two.

The test files are poroff's `test/cases`. The fuzz files are splices
of the test files' lines, with no `sh` line in any of them, because
the C programs and poroff run `sh` commands for real.

| | Files | ALL | POR | CONLY | BOTH | MINE |
|---|---|---|---|---|---|---|
| pic tests | 60 | 45 | 10 | 3 | 2 | 0 |
| grap tests | 87 | 79 | 6 | 1 | 1 | 0 |
| eqn tests | 144 | 132 | 11 | 0 | 1 | 0 |
| pic fuzz | 400 | 192 | 208 | 0 | 0 | 0 |
| grap fuzz | 400 | 227 | 173 | 0 | 0 | 0 |
| eqn fuzz | 400 | 400 | 0 | 0 | 0 | 0 |

Mine never differs alone. It matches the C on all 1,200 fuzz files.

### Where only the C differs, or all three do

| File | C | Mine | poroff |
|---|---|---|---|
| pic psnoname, include, psmissing | crashes (139) | 1, like each other | 1 |
| grap pushback.g | "inputs nested too deep", then crashes | same tokens, 1 | same as mine |
| pic endfor.pic | crashes (139) | stops at the error, as the C means to | warns and goes on (#7b) |
| pic escapes.pic | flex error, status 2 | one long TEXT token | `? 92` tokens: a byte flex can't match |
| grap endfor.g | crashes (139) | stops at the error | warns and goes on |
| neqn eof-en (in the recorded run) | crashes now and then (139) | 1 | reads the last line as if it ended in a newline |

### Where only poroff differs: test files

All of these are differences poroff chose on purpose, and they are
documented in its PLAN.md and `docs/user/differences.md`.

| Cause (poroff's choice) | pic | grap | eqn |
|---|---|---|---|
| A warning doesn't stop the run (#7b / #1b) | fly, psinps, warnings, long, strings, more | long.g, strings.g | |
| A definition is expanded before flex's read-ahead (#4b) | expand | | |
| A byte above 127 is its own token (#2b) | high | high.g | |
| What `thru`/`define` don't take is an error, not echoed (#3b) | lexerr | ctx.g, errors.g | |
| Parser stack overflow reported once, then exit | deep (C crashes, 139) | | |
| Shell commands have no length limit | | longsh.g | |
| UTF-8 delimiters (#1b) | | | inline-utf8, inline-utf8-one, opt-d-utf8, for eqn and neqn |
| A last line with no newline is read as if it had one | | | eof-en, eof-enrest (the C loops: 124), eof-backslash |

### Where only poroff differs: fuzz files, by poroff's first message

| poroff's first message | pic | grap |
|---|---|---|
| warning: missing quote in string / newline in string | 132 | 152 |
| define needs a name | 36 | 11 |
| warning: .PS found inside .PS/.PE | 13 | |
| thru needs a macro's name or a delimiter | 11 | 4 |
| warning: string too long | 8 | 1 |
| inputs nested too deep | 2 | |
| no message: a byte above 127 (`? 169`) | 6 | 5 |
| Total | 208 | 173 |

In every one of these, the C stops at the warning or error and poroff
carries on, or poroff gives a high byte its own token. The fuzz makes
these common, because splicing lines breaks strings and definitions.

## 5. Conclusions

- **poCoco/R can reproduce these grammars exactly**, as far as random
  sentences can show, including the conflicts bison settles. The work
  is in the transformation: precedence becomes a chain of
  nonterminals, the dangling cases are split out, and pic's shared
  prefixes are left-factored with a "kind" attribute. `TUTORIAL.md`
  walks through it.
- **poCoco/R's generated scanner can't do these lexers.** You don't
  need it to: a hand-written scanner with the same interface works,
  and matches the C token for token.
- **poroff's tables are the safer way to stay identical to upstream.**
  They are exact by construction, need no conflict analysis, and keep
  bison's action timing and error recovery. What they cost is that the
  grammar exists in Oberon only as tables.
- **The ATGs are the better way to own the grammar:** to read it,
  change it, or drop bison and flex from the build. The cost is
  checking every change against bison (`ytool.py` and `cmp.py` make
  that cheap), and taking care over when the actions that touch the
  lexer run.
- **The behavioural differences between mine and poroff are all in the
  lexers and the input layer**, and all are poroff's deliberate
  choices. Ported to my lexers, they would not change any grammar.

## Files

All paths are relative to the directory this file is in.

| What | Where |
|---|---|
| Grammars, token-name builds | `pic/Pic.ATG`, `grap/Grap.ATG`, `eqn/E.ATG`, with `ytrace`, `ctrace`, `t.y`, `s2/` |
| Grammars, lexer builds | `pic-lex/`, `grap-lex/`, `eqn-lex/` (`*dump`, `*parse`, the PART files), built by `mkpiclex.sh`, `mkgraplex.sh`, `mkeqnlex.sh` |
| Sentence tools | `ytool.py`, `build.sh`, `mkscan.py`, `inst.py`, `cmp.py`, `timing.py`, `conv.py`, `fixres.py` |
| C oracles | `oracle/`, built by `oracle/mk*.sh` |
| poroff dumpers | `poroff/PorPic.Mod`, `PorGrap.Mod`, `EqnMain.Mod`, `poreqn.Mod`, built by `poroff/mkpor.sh` |
| Three-way comparison | `cmp3.sh`, `norm.py`, `normgrap.py`, `normeqn.py`; results in `r3pic.txt`, `r3grap.txt`, `r3eqn.txt`, `r3fpic.txt`, `r3fgrap.txt`, `r3feqn.txt`; work files in `cmpout/3/` |
| Test lists and fuzz | `picfiles`, `grapfiles`, `eqnfiles`, `fuzzpic/`, `fuzzgrap/`, `fuzzeqn/`, `fuzz*.py` |

The scripts find this directory from their own location. They take
the other trees they need from environment variables:

| Variable | What | Used by |
|---|---|---|
| `HEIRLOOM` | the heirloom-doctools source tree | `oracle/mk*.sh` |
| `POROFF` | poroff's source tree, already built | `oracle/mkpic.sh`, `oracle/mkgrap.sh`, `poroff/mkpor.sh`, the `fuzz*.py` and `cmp*.sh` scripts |
| `POCOCO` | the pococo-r checkout, already built | `build.sh`, `mk*lex.sh` |
| `POCLIB` | poc's library directory (default `$HOME/.local/lib/poc`) | the scripts that compile Oberon |

The file lists (`picfiles`, `grapfiles`, `eqnfiles`) and the results name
poroff's tests relative to `$POROFF` (`test/cases/pic/arcs.in`), and
the one upstream test with a literal `$HEIRLOOM/` in front. The
`cmp*.sh` scripts resolve both; a name found in the current directory
is used as it is.

To rerun a comparison: `sh cmp3.sh pic $(cat picfiles)`. Set `V=1` to
see the diffs, and for grap fuzz set
`GRAPLEX=$PWD/oracle/graplex-nosh`. The C eqn crashes now and then on
the `eof-*` files, so one of them may come out BOTH instead of POR.
