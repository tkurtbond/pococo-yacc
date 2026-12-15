# GNUmakefile: build the parsers, lexers, oracles and poroff drivers,
# and run the checks.  `make help` lists the targets.
#
# Set these in the environment or on the command line:
#   HEIRLOOM  the heirloom-doctools source tree
#   POROFF    the poroff source tree, already built
#   POCOCO    a built pococo-r checkout
#   POCLIB    the poc library directory (default $HOME/.local/lib/poc)

LANGS := pic grap eqn
PY    := python3 -I
POCLIB ?= $(HOME)/.local/lib/poc
export HEIRLOOM POROFF POCOCO POCLIB

# The ATG's name in each language directory
X_pic  := Pic
X_grap := Grap
X_eqn  := E
# The yacc grammar, in $(HEIRLOOM)
Y_pic  := pic/picy.y
Y_grap := grap/grap.y
Y_eqn  := eqn/e.y
# The lexer's binaries, in <lang>-lex
DUMP_pic  := picdump
DUMP_grap := grapdump
DUMP_eqn  := edump
PARSE_pic  := picparse
PARSE_grap := grapparse
PARSE_eqn  := eparse
# The C oracle cmp3.sh uses
ORACLE_pic  := oracle/piclex
ORACLE_grap := oracle/graplex
ORACLE_eqn  := oracle/eqnlex

# $(call need,VAR...): stop with a message if a variable is unset; used
# in recipes, so only the targets that need a tree ask for it
need = $(foreach v,$(1),$(if $($(v)),,$(error $(v) is not set: see the top of GNUmakefile)))

.DELETE_ON_ERROR:
.PHONY: all help grammars sentences lexers oracles poroff check \
  check-grammars check-lexers check-fuzz clean rebuild-poroff

all: grammars lexers oracles poroff

help:
	@echo 'Build:'
	@echo '  all             everything below but the sentences'
	@echo '  grammars        bison trace parsers (ytrace) and poCoco/R ones (ctrace)'
	@echo '  sentences       2000 random sentences per language, in <lang>/s2'
	@echo '  lexers          the hand-written lexers: <lang>-lex/{dump,parse}'
	@echo '  oracles         the C lexers from heirloom-doctools, in oracle/'
	@echo '  poroff          poroff lexer dumpers, in poroff/'
	@echo '  rebuild-poroff  the same, even if up to date (after changing poroff)'
	@echo 'Check:'
	@echo '  check           all the checks below'
	@echo '  check-grammars  check-grammar-{pic,grap,eqn}: same labels and errors as bison, same for/if timing'
	@echo '  check-lexers    check-lex-{pic,grap,eqn}: three-way lexer comparison on the test files, against r3<lang>.txt'
	@echo '  check-fuzz      check-fuzz-{pic,grap,eqn}: the same on fuzz<lang>/, against r3f<lang>.txt'
	@echo '  clean           remove every generated file (git clean -X)'

# ---------------------------------------------------------------- grammars

grammars:  $(foreach L,$(LANGS),$(L)/ytrace $(L)/ctrace)
sentences: $(foreach L,$(LANGS),$(L)/s2/.done)

# Each language's sentences come from its heirloom grammar, but grap's
# come from grap/t.y, as in the recorded results (the same grammar)
G_pic  = $(HEIRLOOM)/$(Y_pic)
G_grap = grap/t.y
G_eqn  = $(HEIRLOOM)/$(Y_eqn)
grap/s2/.done: grap/t.y

define grammar_rules
$(1)/t.y: ytool.py
	$$(call need,HEIRLOOM)$(PY) ytool.py trace $$(HEIRLOOM)/$(Y_$(1)) $$@

$(1)/ytrace: $(1)/t.y
	cd $(1) && bison -y -Wno-conflicts-sr -Wno-conflicts-rr -o t.c t.y && gcc -O -w -o ytrace t.c

$(1)/s2/.done: ytool.py
	$$(call need,HEIRLOOM)rm -rf $(1)/s2
	$(PY) ytool.py gen $$(G_$(1)) 2000 1 $(1)/s2
	touch $$@

$(1)/ctrace: $(1)/$(X_$(1)).ATG build.sh mkscan.py inst.py lib/Frame.txt
	$$(call need,POCOCO)./build.sh $(X_$(1)) $(1)

check-grammar-$(1): $(1)/ytrace $(1)/ctrace $(1)/s2/.done
	$(PY) cmp.py $(1)
	$(PY) timing.py $(1)
endef
$(foreach L,$(LANGS),$(eval $(call grammar_rules,$(L))))

# ---------------------------------------------------------------- lexers

lexers: $(foreach L,$(LANGS),$(L)-lex/$(DUMP_$(L)) $(L)-lex/$(PARSE_$(L)))

pic-lex/picdump pic-lex/picparse &: mkpiclex.sh mkscan.py lib/Frame.txt \
    $(wildcard pic-lex/Pic.ATG pic-lex/*.part pic-lex/PicDump.Mod pic-lex/PicMain.Mod)
	$(call need,POCOCO)./mkpiclex.sh

grap-lex/grapdump grap-lex/grapparse &: mkgraplex.sh mkscan.py lib/Frame.txt \
    $(wildcard grap-lex/Grap.ATG grap-lex/*.part grap-lex/GrapDump.Mod grap-lex/GrapMain.Mod)
	$(call need,POCOCO)./mkgraplex.sh

eqn-lex/edump eqn-lex/eparse &: mkeqnlex.sh mkscan.py lib/Frame.txt \
    $(wildcard eqn-lex/E.ATG eqn-lex/*.part eqn-lex/EDump.Mod eqn-lex/EMain.Mod)
	$(call need,POCOCO)./mkeqnlex.sh

# ---------------------------------------------------------------- oracles

oracles: oracle/piclex oracle/picfull oracle/graplex oracle/graplex-nosh oracle/eqnlex

oracle/piclex: oracle/mkpic.sh
	$(call need,HEIRLOOM POROFF)oracle/mkpic.sh
oracle/picfull: oracle/mkpicfull.sh
	$(call need,HEIRLOOM)oracle/mkpicfull.sh
oracle/graplex oracle/graplex-nosh oracle/grap.defines &: oracle/mkgrap.sh oracle/nosystem.c
	$(call need,HEIRLOOM POROFF)oracle/mkgrap.sh
oracle/eqnlex: oracle/mkeqn.sh oracle/eqnlexdump.c
	$(call need,HEIRLOOM)oracle/mkeqn.sh

# ---------------------------------------------------------------- poroff

poroff: poroff/porpic poroff/porgrap poroff/poreqn

poroff/porpic poroff/porgrap poroff/poreqn &: poroff/mkpor.sh $(wildcard poroff/*.Mod) oracle/grap.defines
	$(call need,POROFF)poroff/mkpor.sh

rebuild-poroff: oracle/grap.defines
	$(call need,POROFF)poroff/mkpor.sh

# ---------------------------------------------------------------- checks

check: check-grammars check-lexers check-fuzz
check-grammars: $(LANGS:%=check-grammar-%)
check-lexers:   $(LANGS:%=check-lex-%)
check-fuzz:     $(LANGS:%=check-fuzz-%)

# The C eqn crashes now and then on the eof-* files, which turns a POR
# result into BOTH, so the eqn comparison counts those two as the same.
NORM_eqn := sed -E 's,^BOTH (.*/eof-),POR \1,'
NORM_pic := cat
NORM_grap := cat
# The fuzz input holds no sh lines, but take no chances with grap's
FUZZENV_grap := GRAPLEX=$(CURDIR)/oracle/graplex-nosh
FUZZDEP_grap := oracle/graplex-nosh

# $(call cmp3,lang,files,recorded,output[,env])
define cmp3
	@mkdir -p cmpout
	$(5) CMP3DIR=$(CURDIR)/cmpout/3-$(4) ./cmp3.sh $(1) $(2) > cmpout/$(4).txt 2>/dev/null || true
	@$(NORM_$(1)) $(3) > cmpout/$(4).want; $(NORM_$(1)) cmpout/$(4).txt > cmpout/$(4).got
	@if diff -u cmpout/$(4).want cmpout/$(4).got; then \
	  echo "$(4): same as $(3): $$(cut -d' ' -f1 cmpout/$(4).txt | sort | uniq -c | tr -s ' \n' ' ')"; \
	else echo "$(4): differs from $(3)"; exit 1; fi
endef

define lex_check_rules
check-lex-$(1): $(1)-lex/$(DUMP_$(1)) $(ORACLE_$(1)) poroff/por$(1)
	$$(call need,POROFF)$$(call cmp3,$(1),$$$$(cat $(1)files),r3$(1).txt,r3$(1))

check-fuzz-$(1): $(1)-lex/$(DUMP_$(1)) $(ORACLE_$(1)) $(FUZZDEP_$(1)) poroff/por$(1)
	$$(call cmp3,$(1),fuzz$(1)/*,r3f$(1).txt,r3f$(1),$(FUZZENV_$(1)))
endef
$(foreach L,$(LANGS),$(eval $(call lex_check_rules,$(L))))

.PHONY: $(foreach L,$(LANGS),check-grammar-$(L) check-lex-$(L) check-fuzz-$(L))

# ---------------------------------------------------------------- clean

clean:
	git clean -fdXq
