# picsyn.py FILE CWD: which pictures of FILE have a syntax error, by
# upstream's grammar (pic/ytrace, action-free bison) on upstream's
# tokens (oracle/piclex), and by picparse (Pic.ATG on the hand-written
# scanner)
import sys, os, subprocess, re
top = os.path.dirname(os.path.abspath(__file__))
f, cwd = sys.argv[1], sys.argv[2]
r = subprocess.run([top + '/oracle/piclex', f], cwd=cwd, capture_output=True, timeout=20)
open(top + '/cmpout/syn.raw', 'wb').write(r.stdout)
n = subprocess.run(['python3', '-I', top + '/norm.py', 'oracle', top + '/oracle/picb/y.tab.h',
                    top + '/cmpout/syn.raw'], capture_output=True, text=True).stdout.split('\n')
pics, cur = [], []
for l in n:
    if not l: continue
    name = l.split()[0]
    if name in ('EOF',) or name == '?' and int(l.split()[1]) >= 128:
        pics.append(cur); cur = []
    else:
        cur.append('UMINUS' if name == '?' else name)
up = set()
for i, p in enumerate(pics, 1):
    y = subprocess.run([top + '/pic/ytrace'], input=' '.join(p) + '\n', capture_output=True, text=True, timeout=10)
    if 'syntax error' in y.stdout.split('\n'): up.add(i)
m = subprocess.run([top + '/pic-lex/picparse', f], cwd=cwd, capture_output=True, text=True, timeout=20)
mine = {int(x) for x in re.findall(r'picture (\d+): syntax error', m.stderr)}
npm = re.search(r'pictures (\d+)', m.stderr)
print('%s pictures %d/%s upstream-errors %s mine %s %s' % (f.split('/')[-1], len(pics),
      npm.group(1) if npm else '?', sorted(up), sorted(mine), 'SAME' if up == mine else 'DIFF'))
