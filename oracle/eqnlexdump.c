/*
 * eqnlexdump: upstream eqn with its parser (e.y's yyparse) replaced by
 * a loop that reads each equation's tokens through eqn's own lexer
 * (lex.c, io.c, lookup.c), as yyparse would, and prints one line for
 * each to fd 3 (stderr if fd 3 is not open): "tok N" and, for CONTIG
 * and QTEXT, the text quoted. eqn's own output (the document's text and
 * what init and the keywords print) still goes to stdout.
 */
#include <stdio.h>
#include <string.h>
#include "e.h"
#include "y.tab.h"

YYSTYPE yylval, yyval;

extern int yylex(void);

static FILE *tf;

static void
pstring(const char *s)
{
	fputc('"', tf);
	for (; *s; s++) {
		if (*s == '\n')
			fputs("\\n", tf);
		else if (*s == '\t')
			fputs("\\t", tf);
		else if (*s == '\\' || *s == '"')
			fprintf(tf, "\\%c", *s);
		else
			fputc(*s, tf);
	}
	fputc('"', tf);
}

int
yyparse(void)
{
	int t;

	if (tf == NULL) {
		tf = fdopen(3, "w");
		if (tf == NULL)
			tf = stderr;
		setvbuf(tf, NULL, _IOLBF, 0);
	}
	do {
		t = yylex();
		fprintf(tf, "tok %d", t);
		if (t == CONTIG || t == QTEXT) {
			fputc(' ', tf);
			pstring(yylval.str);
		}
		fputc('\n', tf);
	} while (t > 0);
	return 0;
}
