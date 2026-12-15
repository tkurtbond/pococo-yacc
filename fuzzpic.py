# fuzzpic.py N: write fuzzpic/fNNN.ms, pictures from shuffled and spliced
# lines of the pic tests (no sh, Endfor or .PS < lines: the oracle runs
# sh's commands, and crashes on the others)
import random, sys, os, glob
random.seed(7)
lines = []
# picfiles names poroff's test files relative to $POROFF, poroff's source tree,
# or to $HEIRLOOM when they begin with a literal $HEIRLOOM/
for f in open('picfiles').read().split():
    f = os.environ['HEIRLOOM'] + f[9:] if f.startswith('$HEIRLOOM/') else os.path.join(os.environ['POROFF'], f)
    for l in open(f, encoding='latin-1'):
        if 'sh' in l or 'Endfor' in l or '<' in l and l.startswith('.PS') or '\0' in l or '\\\\\\\\' in l: continue
        if l.startswith('.PS') or l.startswith('.PE'): continue
        lines.append(l)
for n in range(int(sys.argv[1])):
    out = []
    for p in range(random.randint(1, 3)):
        out.append('text before\n.PS\n')
        for i in range(random.randint(1, 15)):
            l = random.choice(lines)
            if random.random() < 0.3:
                m = random.choice(lines); k = random.randint(0, len(l)); l = l[:k] + m[random.randint(0, len(m)):]
            out.append(l if l.endswith('\n') else l + '\n')
        out.append('.PE\n')
    open('fuzzpic/f%03d.ms' % n, 'w', encoding='latin-1').write(''.join(out))
