"""ytool.py: a yacc grammar as a tracing bison parser, and random sentences.

  python3 -I ytool.py trace G.y OUT.y   bison grammar whose actions print
                                        their rule's label, and whose yylex
                                        reads token names, one per line
  python3 -I ytool.py gen G.y N SEED OUTDIR   N sentences, half valid
  python3 -I ytool.py rules G.y         the labels, with each rule

A rule's label is lhs.k, k counting that lhs's alternatives from 1;
a mid-rule action is lhs.k.m. Only rules with an action print.
Punctuation tokens are named as in PUNCT.
"""
import random, re, sys, os

PUNCT = {'{': 'LBRACE', '}': 'RBRACE', '[': 'LBRACK', ']': 'RBRACK',
         '(': 'LPAREN', ')': 'RPAREN', ',': 'COMMA', ':': 'COLON',
         '.': 'PERIOD', '=': 'ASSIGN', '+': 'PLUS', '-': 'MINUS',
         '*': 'STAR', '/': 'SLASH', '%': 'PERCENT', '^': 'CARET'}


def skip_braced(s, i):
    """s[i] == '{': index after the matching '}'"""
    depth = 0
    n = len(s)
    while i < n:
        c = s[i]
        if c in '"\'':
            j = i + 1
            while s[j] != c:
                j += 2 if s[j] == '\\' else 1
            i = j + 1
            continue
        if s.startswith('/*', i):
            i = s.index('*/', i) + 2
            continue
        if c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise ValueError('unclosed action')


def tokenize_rules(s):
    toks = []
    i, n = 0, len(s)
    while i < n:
        c = s[i]
        if c.isspace():
            i += 1
        elif s.startswith('/*', i):
            i = s.index('*/', i) + 2
        elif c == '{':
            j = skip_braced(s, i)
            toks.append(('act', s[i:j]))
            i = j
        elif c == "'":
            j = i + 1
            while s[j] != "'":
                j += 2 if s[j] == '\\' else 1
            toks.append(('sym', s[i:j + 1]))
            i = j + 1
        elif c in ':|;':
            toks.append((c, c))
            i += 1
        elif s.startswith('%prec', i):
            i += 5
            m = re.compile(r'\s*(\S+)').match(s, i)
            toks.append(('prec', m.group(1)))
            i = m.end()
        elif c == '$' or c == '<':
            raise ValueError('unexpected %r at %d' % (c, i))
        else:
            m = re.compile(r'[A-Za-z_.][A-Za-z_.0-9]*').match(s, i)
            if not m:
                raise ValueError('bad char %r at %d: %r' % (c, i, s[i:i+40]))
            toks.append(('sym', m.group(0)))
            i = m.end()
    return toks


class Grammar:
    def __init__(self, path):
        text = open(path, encoding='latin-1').read()
        # drop %{ %} blocks
        text = re.sub(r'%\{.*?%\}', '', text, flags=re.S)
        parts = text.split('\n%%')
        decls, rules = parts[0], parts[1]
        self.decls = []
        self.tokens = []      # named tokens, in order
        self.start = None
        d = re.sub(r'%union\s*\{.*?\}', '', decls, flags=re.S)
        d = re.sub(r'/\*.*?\*/', '', d, flags=re.S)
        for line in d.split('\n'):
            line = line.strip()
            m = re.match(r'%(token|left|right|nonassoc)\b(.*)', line)
            if m:
                words = re.sub(r'<\w+>', '', m.group(2)).split()
                words = [w for w in words if not w.isdigit()]
                for w in words:
                    if not w.startswith("'") and w not in self.tokens:
                        self.tokens.append(w)
                self.decls.append('%' + m.group(1) + ' ' + ' '.join(words))
            m = re.match(r'%start\s+(\S+)', line)
            if m:
                self.start = m.group(1)
        # rules: list of (lhs, k, items, prec), items: ('sym', x) or ('act', label)
        self.rules = []
        toks = tokenize_rules(rules)
        i = 0
        count = {}
        while i < len(toks):
            lhs = toks[i][1]
            assert toks[i + 1][0] == ':', toks[i:i + 3]
            i += 2
            alt = []
            while True:
                t = toks[i]
                if t[0] == 'sym' and i + 1 < len(toks) and toks[i + 1][0] == ':':
                    # a rule that ends without ';'
                    count[lhs] = count.get(lhs, 0) + 1
                    self.rules.append((lhs, count[lhs], alt))
                    break
                if t[0] in '|;':
                    count[lhs] = count.get(lhs, 0) + 1
                    self.rules.append((lhs, count[lhs], alt))
                    alt = []
                    i += 1
                    if t[0] == ';':
                        break
                else:
                    alt.append(t)
                    i += 1
            if i < len(toks) and toks[i][0] != 'sym':
                raise ValueError(toks[i])
        if self.start is None:
            self.start = self.rules[0][0]
        self.nonterms = {r[0] for r in self.rules}
        self.prods = {}
        for r in self.rules:
            self.prods.setdefault(r[0], []).append(r)

    def label_items(self, rule):
        """items with action labels: the last action is lhs.k, others lhs.k.m"""
        lhs, k, alt = rule
        acts = [j for j, t in enumerate(alt) if t[0] == 'act']
        out = []
        m = 0
        for j, t in enumerate(alt):
            if t[0] == 'act':
                if j == len(alt) - 1:
                    out.append(('act', '%s.%d' % (lhs, k)))
                else:
                    m += 1
                    out.append(('act', '%s.%d.%d' % (lhs, k, m)))
            else:
                out.append(t)
        return out

    def is_term(self, x):
        return x.startswith("'") or x not in self.nonterms

    def tokname(self, x):
        if x.startswith("'"):
            return PUNCT[x[1:-1]]
        return x


def trace(g, out):
    w = []
    w.append('%{\n#include <stdio.h>\n#include <string.h>\n#include <stdlib.h>\n'
             'int yylex(void); void yyerror(const char *);\n%}')
    w += g.decls
    w.append('%start ' + g.start)
    w.append('%%')
    for rule in g.rules:
        items = g.label_items(rule)
        s = []
        for t in items:
            if t[0] == 'sym':
                s.append(t[1])
            elif t[0] == 'prec':
                s.append('%prec ' + t[1])
            else:
                s.append('{ printf("%s\\n"); }' % t[1])
        w.append('%s : %s ;' % (rule[0], ' '.join(s)))
    w.append('%%')
    names = ['{"%s", %s}' % (t, t) for t in g.tokens if t != 'error']
    names += ['{"%s", \'%s\'}' % (v, k) for k, v in PUNCT.items()]
    w.append('static struct { const char *n; int c; } tab[] = {\n  %s,\n  {0, 0}};'
             % ',\n  '.join(names))
    w.append(r'''
int yylex(void) {
  char b[100];
  int i;
  if (scanf("%99s", b) != 1) { printf("tok EOF\n"); return 0; }
  printf("tok %s\n", b);
  for (i = 0; tab[i].n; i++) if (strcmp(tab[i].n, b) == 0) return tab[i].c;
  fprintf(stderr, "unknown token %s\n", b); exit(2);
}
void yyerror(const char *s) { printf("syntax error\n"); }
int main(void) { yyparse(); return 0; }
''')
    open(out, 'w').write('\n'.join(w) + '\n')


def gen(g, n, seed, outdir):
    rnd = random.Random(seed)
    # the shortest derivation length of each nonterminal, for termination
    INF = 10 ** 9
    short = {x: INF for x in g.nonterms}
    changed = True
    while changed:
        changed = False
        for lhs, k, alt in g.rules:
            l = 0
            for t in alt:
                if t[0] == 'sym' and t[1] != 'error':
                    l += 1 if g.is_term(t[1]) else short[t[1]]
                elif t[0] == 'sym':
                    l = INF
            if l < short[lhs]:
                short[lhs] = l
                changed = True

    def altlen(alt):
        l = 0
        for t in alt:
            if t[0] == 'sym':
                if t[1] == 'error':
                    return INF
                l += 1 if g.is_term(t[1]) else short[t[1]]
        return l

    def derive(x, depth, out):
        if g.is_term(x):
            out.append(g.tokname(x))
            return
        alts = [r[2] for r in g.prods[x] if altlen(r[2]) < INF]
        if depth > 7 or len(out) > 60:
            m = min(altlen(a) for a in alts)
            alts = [a for a in alts if altlen(a) == m]
        alt = rnd.choice(alts)
        for t in alt:
            if t[0] == 'sym':
                derive(t[1], depth + 1, out)

    terms = [t for t in g.tokens if t != 'error'] + list(PUNCT.values())
    used = set()
    for lhs, k, alt in g.rules:
        for t in alt:
            if t[0] == 'sym' and g.is_term(t[1]) and t[1] != 'error':
                used.add(g.tokname(t[1]))
    terms = [t for t in terms if t in used]
    os.makedirs(outdir, exist_ok=True)
    for i in range(n):
        out = []
        derive(g.start, 0, out)
        if i % 2 == 1 and out:
            j = rnd.randrange(len(out) + 1)
            op = rnd.randrange(3)
            if op == 0 and j < len(out):
                del out[j]
            elif op == 1:
                out.insert(j, rnd.choice(terms))
            elif j < len(out):
                out[j] = rnd.choice(terms)
        open(os.path.join(outdir, 's%05d.txt' % i), 'w').write('\n'.join(out) + '\n')


if __name__ == '__main__':
    g = Grammar(sys.argv[2])
    if sys.argv[1] == 'trace':
        trace(g, sys.argv[3])
    elif sys.argv[1] == 'gen':
        gen(g, int(sys.argv[3]), int(sys.argv[4]), sys.argv[5])
    elif sys.argv[1] == 'rules':
        for rule in g.rules:
            items = g.label_items(rule)
            print('%-14s %s : %s' % ('%s.%d' % rule[:2], rule[0], ' '.join(
                t[1] if t[0] == 'sym' else ('%prec ' + t[1] if t[0] == 'prec' else '{' + t[1] + '}')
                for t in items)))
