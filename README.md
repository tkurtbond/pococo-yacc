# pococo-yacc

The pic, grap and eqn yacc grammars from Heirloom doctools, rewritten as
LL(1) poCoco/R grammars and checked against bison, with hand-written
lexers checked against the C lexers and against poroff's.

- `TUTORIAL.md`: how to rewrite a yacc grammar for poCoco/R, using these
  three as examples.
- `COMPARISON.md`: how the grammars and lexers compare with the C
  originals and with poroff, and what each file here is.

## What you need

Generated files are not kept in the repository; the scripts rebuild
them. They find the other trees through these variables:

| Variable | What it names |
|---|---|
| `HEIRLOOM` | the heirloom-doctools source tree |
| `POROFF` | the poroff source tree |
| `POCOCO` | a built pococo-r checkout (`$POCOCO/build/pococo`) |
| `POCLIB` | the poc library directory (default `$HOME/.local/lib/poc`) |

You also need GNU make 4.3 or later, bison, gcc, flex, poc and Python 3.

## Building and checking

```sh
export HEIRLOOM=... POROFF=... POCOCO=...
make all sentences    # parsers, lexers, C oracles, poroff dumpers, sentences
make check            # every check; make help lists the others
```

`make check-grammars` runs both parsers on 2000 generated sentences per
language and requires the same rule labels, the same error token, and
the same timing for the actions that steer the lexer.
`make check-lexers` and `make check-fuzz` run the C lexer, the
hand-written one and poroff's on the test files and on the fuzz inputs,
and compare each file's class (ALL, POR, MINE, CONLY, BOTH) with the
recorded `r3*.txt`. `make clean` removes everything generated. After
changing poroff, rebuild its dumpers with `make rebuild-poroff`.

The pic and grap oracles and poroff's drivers run `sh` commands found
in their input, so never feed them input with `sh` lines you have not
read. Use `oracle/graplex-nosh` for grap fuzz input.
