# norm.py oracle|mine ytab FILE: the tok lines of a piclexdump (oracle)
# or picdump (mine) output, as "NAME value", one canonical form for both
import sys, re, struct
side, ytab, path = sys.argv[1:4]
PUNCT = {'{': 'LBRACE', '}': 'RBRACE', '[': 'LBRACK', ']': 'RBRACK',
         '(': 'LPAREN', ')': 'RPAREN', ',': 'COMMA', ':': 'COLON',
         '.': 'PERIOD', '=': 'ASSIGN', '+': 'PLUS', '-': 'MINUS',
         '*': 'STAR', '/': 'SLASH', '%': 'PERCENT', '^': 'CARET'}
VALS = {'CORNER': {300: 'EAST', 301: 'WEST', 302: 'NORTH', 303: 'SOUTH', 1: 'CENTER',
                   304: 'NE', 305: 'NW', 306: 'SE', 307: 'SW', 308: 'START', 309: 'END'},
        'ATTR': {287: 'HEIGHT', 288: 'WIDTH', 289: 'RADIUS', 290: 'DIAMETER', 292: 'SIZE',
                 284: 'CW', 285: 'CCW', 4: 'INVIS', 286: 'THEN'},
        'DIR': {274: 'LEFT', 275: 'RIGHT', 276: 'UP', 277: 'DOWN'},
        'TEXTATTR': {1: 'CENTER', 2: 'LJUST', 4: 'RJUST', 8: 'ABOVE', 16: 'BELOW', 32: 'SPREAD'},
        'HEAD': {1: 'HEAD1', 2: 'HEAD2', 3: 'HEAD12'}}
STRS = {'TROFF', 'TEXT', 'VARNAME', 'PLACENAME', 'DOSTR', 'THENSTR', 'ELSESTR', 'DEFNAME'}
num = {}
for m in re.finditer(r"^\s*(\w+) = (\d+),?\s", open(ytab).read() if side == "oracle" else "", re.M):
    num[int(m.group(2))] = m.group(1)
out = []
for line in open(path, encoding='latin-1'):
    line = line.rstrip('\n')
    if side == 'oracle':
        m = re.search(r'tok -?\d+( .*)?$', line)
        if not m:
            continue
        line = m.group(0)
    elif not line.startswith('tok '):
        continue
    if side == 'oracle':
        m = re.match(r'tok (-?\d+) ?(.*)$', line)
        t, rest = int(m.group(1)), m.group(2)
        if t == 0:
            out.append('EOF'); continue
        if t < 0:
            out.append('EOF PE ' + rest if t == -1 and rest else '? %d' % (t + 256)); continue
        if t < 256 and chr(t) in PUNCT:
            name = PUNCT[chr(t)]
        elif t in num and t > 13 or t in num and t <= 13:
            name = num[t]
        else:
            name = '?'
        if name == 'NUMBER':
            bits = int(rest.split()[1], 16)
            rest = struct.unpack('<d', struct.pack('<Q', bits))[0].hex()
        elif name in VALS:
            rest = VALS[name].get(int(rest), rest)
        elif name == 'NTH':
            rest = str(int(rest))
        elif name not in STRS:
            rest = '%d' % t if name == '?' else ''
    else:
        m = re.match(r'tok (\S+) "(.*)"$', line)
        name, rest = m.group(1), m.group(2)
        if name == 'EOF':
            if len(rest) == 1 and ord(rest) >= 128:
                out.append('? %d' % ord(rest))
            else:
                out.append('EOF PE "%s"' % rest if rest else 'EOF')
            continue
        if name == '?':
            c = rest.encode('latin-1').decode('unicode_escape').encode('latin-1')[0] if rest else 0
            out.append('? %d' % c if c >= 128 else '?'); 
            if c < 128: out[-1] = '? %d' % c
            continue
        if name == 'NUMBER':
            rest = float(re.match(r'[0-9.eE+-]*', rest).group(0)).hex()
        elif name == 'NTH':
            rest = str(int(re.match(r'\d+', rest).group(0)))
        elif name in STRS:
            rest = '"%s"' % rest
        elif name not in VALS:
            rest = ''
    out.append((name + ' ' + rest).rstrip())
print('\n'.join(out))
