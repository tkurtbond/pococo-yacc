# normgrap.py oracle|mine ytab FILE: the tok lines of a graplexdump
# (oracle) or grapdump (mine) output, as "NAME value", one form for both
import sys, re, struct
side, ytab, path = sys.argv[1:4]
PUNCT = {'(': 'LPAREN', ')': 'RPAREN', ',': 'COMMA', '=': 'ASSIGN',
         '+': 'PLUS', '-': 'MINUS', '*': 'STAR', '/': 'SLASH',
         '%': 'PERCENT', '^': 'CARET'}
VALS = {'SIDE': {1: 'BOT', 2: 'TOP', 4: 'RIGHT', 8: 'LEFT'},
        'JUST': {1: 'RJUST', 2: 'LJUST', 4: 'ABOVE', 8: 'BELOW'},
        'LINE': {263: 'LINE', 264: 'ARROW'}}
STRS = {'PIC', 'GRAPH', 'THEN', 'ELSE', 'DOSTR', 'STRING', 'NAME', 'VARNAME', 'DEFNAME'}
num = {}
if side == 'oracle':
    for m in re.finditer(r"^\s*(\w+) = (\d+),?\s", open(ytab).read(), re.M):
        num[int(m.group(2))] = m.group(1)
out = []
for line in open(path, encoding='latin-1'):
    line = line.rstrip('\n')
    if side == 'oracle':
        m = re.search(r'tok (-?\d+) ?(.*)$', line)
        if not m:
            continue
        t, rest = int(m.group(1)), m.group(2)
        if t == 0:
            out.append('EOF'); continue
        if t < 0:
            out.append('EOF G2' if t == -1 and rest == '50' else '? %d' % (t + 256)); continue
        if t < 256:
            out.append(PUNCT[chr(t)] if chr(t) in PUNCT else '? %d' % t); continue
        name = num.get(t, '?')
        if name == 'NUMBER':
            bits = int(rest.split()[1], 16)
            rest = struct.unpack('<d', struct.pack('<Q', bits))[0].hex()
        elif name in VALS:
            rest = VALS[name].get(int(rest), rest)
        elif name not in STRS:
            rest = ''
    else:
        m = re.match(r'tok (\S+) "(.*)"$', line)
        if not m:
            continue
        name, rest = m.group(1), m.group(2)
        if name == 'EOF':
            if len(rest) == 1 and ord(rest) >= 128:
                out.append('? %d' % ord(rest))
            else:
                out.append('EOF G2' if rest == 'G2' else 'EOF')
            continue
        if name == '?':
            if re.fullmatch(r'[a-z]+', rest):
                out.append(rest.upper())
            else:
                c = rest.encode('latin-1').decode('unicode_escape').encode('latin-1')[0]
                out.append('? %d' % c)
            continue
        if name == 'NUMBER':
            rest = float(re.match(r'[0-9.]*([eE][+-]?[0-9]+)?', rest).group(0)).hex()
        elif name in STRS:
            rest = '"%s"' % rest
        elif name not in VALS:
            rest = ''
    out.append((name + ' ' + rest).rstrip())
print('\n'.join(out))
