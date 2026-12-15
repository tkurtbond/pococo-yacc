# fuzzgrap.py N: write fuzzgrap/fNNN.ms, graphs from shuffled and spliced
# lines of the grap tests (no sh, Endfor, 0X or .G lines: the oracle
# would run sh's commands, crashes on Endfor, and .G lines would end
# the graphs early). Run the oracle as GRAPLEX=oracle/graplex-nosh too.
import random, sys, os, re
random.seed(7)
lines = []
bad = lambda l: 'sh' in l or 'Endfor' in l or '\0' in l or l.startswith('.G')
# grapfiles names poroff's test files relative to $POROFF, poroff's source tree,
# or to $HEIRLOOM when they begin with a literal $HEIRLOOM/
for f in open('grapfiles').read().split():
    f = os.environ['HEIRLOOM'] + f[9:] if f.startswith('$HEIRLOOM/') else os.path.join(os.environ['POROFF'], f)
    for l in open(f, encoding='latin-1'):
        if not bad(l):
            lines.append(l)
for n in range(int(sys.argv[1])):
    out = []
    for p in range(random.randint(1, 3)):
        out.append('text before\n.G1\n')
        for i in range(random.randint(1, 15)):
            while True:
                l = random.choice(lines)
                if random.random() < 0.3:
                    m = random.choice(lines); k = random.randint(0, len(l)); l = l[:k] + m[random.randint(0, len(m)):]
                if not bad(l): break
            out.append(l if l.endswith('\n') else l + '\n')
        out.append('.G2\n')
    open('fuzzgrap/f%03d.ms' % n, 'w', encoding='latin-1').write(''.join(out))
