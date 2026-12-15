# eqnsyn.py FILE: which equations of FILE have a syntax error, by
# upstream's grammar (eqn/ytrace, action-free bison) on upstream's tokens
# (oracle/eqnlex), and by eparse (E.ATG on the hand-written scanner).
# FILE.args holding -dXY gives both the delimiters.
import sys, subprocess, re, os
top = os.path.dirname(os.path.abspath(__file__))
f = sys.argv[1]
cwd = os.path.dirname(os.path.abspath(f))
opt = []
a = re.sub(r'\.in$', '', f) + '.args'
if os.path.exists(a):
    t = open(a, encoding='latin-1').read().strip()
    if re.fullmatch(r'-d..', t, re.S):
        opt = [t]
r = subprocess.run(['sh', '-c', 'timeout 5 "$0" "$@" 3>&1 >/dev/null 2>/dev/null', top + '/oracle/eqnlex'] + opt + [os.path.abspath(f)],
                   cwd=cwd, capture_output=True)
open(top + '/cmpout/syn.raw', 'wb').write(r.stdout)
n = subprocess.run(['python3', '-I', top + '/normeqn.py', 'oracle', top + '/oracle/eqnb/y.tab.h',
                    top + '/cmpout/syn.raw'], capture_output=True, text=True).stdout.split('\n')
eqs, cur = [], []
for l in n:
    if not l: continue
    name = l.split()[0]
    if name == 'EOF':
        eqs.append(cur); cur = []
    else:
        cur.append(name)
up = set()
for i, p in enumerate(eqs, 1):
    y = subprocess.run([top + '/eqn/ytrace'], input=' '.join(p) + '\n', capture_output=True, text=True, timeout=10)
    if 'syntax error' in y.stdout.split('\n'): up.add(i)
m = subprocess.run(['timeout', '5', top + '/eqn-lex/eparse'] + opt + [os.path.abspath(f)], cwd=cwd, capture_output=True, text=True, errors='replace')
mine = {int(x) for x in re.findall(r'equation (\d+): syntax error', m.stderr)}
npm = re.search(r'equations (\d+)', m.stderr)
print('%s equations %d/%s upstream-errors %s mine %s %s' % (f.split('/')[-1], len(eqs),
      npm.group(1) if npm else '?', sorted(up), sorted(mine), 'SAME' if up == mine else 'DIFF'))
