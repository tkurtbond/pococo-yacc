# cmp.py dir: compare dir/ytrace and dir/ctrace on dir/s2/*.txt
import sys, os, subprocess, glob, collections
d = sys.argv[1]
def run(prog, f):
    r = subprocess.run([os.path.join(d, prog)], stdin=open(f), capture_output=True, text=True, timeout=10)
    return r.stdout.split('\n')
def parse(lines):
    acts, ntok, lag, err = [], 0, [], None
    for l in lines:
        if l.startswith('tok'): ntok += 1
        elif l == 'syntax error': err = ntok; break
        elif l: acts.append(l); lag.append(ntok)
    return acts, lag, err
st = collections.Counter(); lags = collections.Counter(); bad = []
for f in sorted(glob.glob(os.path.join(d, 's2', '*.txt'))):
    ay, ly, ey = parse(run('ytrace', f))
    ac, lc, ec = parse(run('ctrace', f))
    if ey is None:
        st['valid'] += 1
        if ec is None and ay == ac:
            st['valid, same actions'] += 1
            for a, b in zip(ly, lc): lags[b - a] += 1
        else: bad.append(f)
    else:
        st['invalid'] += 1
        n = min(len(ay), len(ac))
        if ec == ey and ay[:n] == ac[:n]: st['invalid, same error token'] += 1
        else: bad.append(f)
print(dict(st)); print('Coco lag in tokens:', dict(lags))
for f in bad[:10]: print(f)
sys.exit(1 if bad else 0)
