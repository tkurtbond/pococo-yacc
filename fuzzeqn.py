# fuzzeqn.py N: write fuzzeqn/fNNN.ms, documents of display and in-line
# equations from shuffled and spliced lines of the eqn tests and from
# random keyword soup (no 0X: eqn takes it for its default delimiter)
import random, sys, os
random.seed(7)
lines = []
# eqnfiles names poroff's test files relative to $POROFF, poroff's source tree,
# or to $HEIRLOOM when they begin with a literal $HEIRLOOM/
for f in open('eqnfiles').read().split():
    f = os.environ['HEIRLOOM'] + f[9:] if f.startswith('$HEIRLOOM/') else os.path.join(os.environ['POROFF'], f)
    for l in open(f, encoding='latin-1'):
        if '\0' not in l:
            lines.append(l)
words = ('sub sup from to sum hat vec dyad dot dotdot bar tilde under prod int integral union inter '
         'pile lpile cpile rpile over sqrt above size font fat roman italic bold left right up down '
         'fwd back mark lineup matrix col lcol ccol rcol gsize gfont include x y 1 2.5 a+b { } { } '
         '~ ^ \t "q" "a\\"b" \\"x ( ) [ ] f g .EN . .x .E .EN. sin alpha >= ccol lcol').split(' ')
special = ['define f "x sup 2"', 'define g |f over y|', 'tdefine h "h h"', 'ndefine f "z"',
           'delim $$', 'delim off', 'delim @#', 'gsize 12', 'gfont R', 'define x "{"', 'include "z"']
def soup():
    if random.random() < 0.15:
        return random.choice(special)
    return ' '.join(random.choice(words) for i in range(random.randint(1, 8)))
def line():
    r = random.random()
    if r < 0.4:
        l = random.choice(lines)
        if random.random() < 0.3:
            m = random.choice(lines); k = random.randint(0, len(l)); l = l[:k] + m[random.randint(0, len(m)):]
        l = l.rstrip('\n')
    else:
        l = soup()
    return l + '\n'
for n in range(int(sys.argv[1])):
    out = []
    if random.random() < 0.5:
        out.append('.EQ\ndelim %s\n.EN\n' % random.choice(['$$', '##', '%%', '$%', '{}', 'off']))
    for p in range(random.randint(1, 4)):
        out.append('text before\n')
        if random.random() < 0.3:
            out.append('in line $%s$ and $%s$ more\n' % (soup(), soup()))
        out.append(random.choice(['.EQ\n', '.EQ I\n', '. EQ\n', '.EQ (1)\n']))
        for i in range(random.randint(0, 8)):
            out.append(line())
        out.append(random.choice(['.EN\n', '.EN\n', '.EN\n', '. EN\n', '.EN rest\n', '.EN.\n']))
    open('fuzzeqn/f%03d.ms' % n, 'w', encoding='latin-1').write(''.join(out))
