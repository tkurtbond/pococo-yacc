# normeqn.py oracle|mine ytab FILE: the tok lines of an eqnlexdump
# (oracle) or edump (mine) output, as "NAME" or, for CONTIG and QTEXT,
# "NAME "text"", one form for both
import sys, re
side, ytab, path = sys.argv[1:4]
num = {123: 'LBRACE', 125: 'RBRACE'}
if side == 'oracle':
    for m in re.finditer(r"^\s*(\w+) = (\d+),?\s", open(ytab).read(), re.M):
        num[int(m.group(2))] = m.group(1)
out = []
for line in open(path, encoding='latin-1'):
    line = line.rstrip('\n')
    if side == 'oracle':
        m = re.match(r'tok (-?\d+) ?(.*)$', line)
        if not m:
            continue
        t, rest = int(m.group(1)), m.group(2)
        name = 'EOF' if t <= 0 else num.get(t, '? %d' % t)
    else:
        m = re.match(r'tok (\S+) (".*")$', line)
        if not m:
            continue
        name, rest = m.group(1), m.group(2)
    if name not in ('CONTIG', 'QTEXT'):
        rest = ''
    out.append((name + ' ' + rest).rstrip())
print('\n'.join(out))
