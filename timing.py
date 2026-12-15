# timing.py dir: for each valid sentence, check that the for/if actions
# come at the same token in both traces
import sys, subprocess, glob, re
d = sys.argv[1]
def run(prog, f):
    out = subprocess.run([f'{d}/{prog}'], stdin=open(f), capture_output=True, text=True).stdout.split('\n')
    if any('syntax error' in l for l in out): return None
    n, r = 0, []
    for l in out:
        if l.startswith('tok'): n += 1
        elif re.match(r'(for|if)\.\d', l): r.append((l, n))
    return r
bad = tot = 0
for f in sorted(glob.glob(f'{d}/s2/*.txt')):
    y = run('ytrace', f)
    if not y: continue
    c = run('ctrace', f)
    tot += len(y)
    if y != c:
        bad += 1
        if bad < 5: print(f, y, c)
print(d, 'for/if actions:', tot, 'files with different timing:', bad)
sys.exit(1 if bad else 0)
