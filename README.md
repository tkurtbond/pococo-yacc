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

You also need bison, gcc, flex (for the C oracles), poc and Python 3.

## Building and checking

Run these from the top of the repository.

```sh
# Token-name builds: bison's trace parser, sentences, poCoco/R parser
for x in pic:pic/picy.y grap:grap/grap.y eqn:eqn/e.y; do
  n=${x%%:*}
  python3 ytool.py trace "$HEIRLOOM/${x#*:}" $n/t.y
  (cd $n && bison -y -o t.c t.y && gcc -O -w -o ytrace t.c)
  python3 ytool.py gen "$HEIRLOOM/${x#*:}" 2000 1 $n/s2
done
./build.sh Pic pic; ./build.sh Grap grap; ./build.sh E eqn
python3 cmp.py pic; python3 timing.py pic     # and grap, eqn

# Hand-written lexers, C oracles and poroff drivers
./mkpiclex.sh; ./mkgraplex.sh; ./mkeqnlex.sh
oracle/mkpic.sh; oracle/mkpicfull.sh; oracle/mkgrap.sh; oracle/mkeqn.sh
poroff/mkpor.sh

# Three-way comparisons; the r3*.txt files are the recorded results
./cmp3.sh pic $(cat picfiles)
./cmp3.sh pic fuzzpic/*
```

The pic and grap oracles and poroff's drivers run `sh` commands found
in their input, so never feed them input with `sh` lines you have not
read. Use `oracle/graplex-nosh` for grap fuzz input.
