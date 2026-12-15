# conv.py file.ATG: declare the literals of the productions as named tokens
import sys, re
f = sys.argv[1]
s = open(f, encoding='latin-1').read()
open(f + '.lit', 'w', encoding='latin-1').write(s)
head, prods = s.split('\nPRODUCTIONS\n')
# walk the productions, skipping (. .) and IF ( ... ) resolvers
out, names, i = [], [], 0
while i < len(prods):
    if prods.startswith('(.', i):
        j = prods.index('.)', i) + 2; out.append(prods[i:j]); i = j
    elif re.match(r'IF\s*\(', prods[i:]) and (i == 0 or not prods[i-1].isalnum()):
        j = prods.index('(', i); depth = 0
        while True:
            c = prods[j]; depth += (c == '(') - (c == ')'); j += 1
            if depth == 0: break
        out.append(prods[i:j]); i = j
    elif prods.startswith('(*', i):
        j = prods.index('*)', i) + 2; out.append(prods[i:j]); i = j
    elif prods[i] == '"':
        j = prods.index('"', i + 1); n = prods[i+1:j]
        assert re.fullmatch(r'[A-Z][A-Z0-9]*', n), n
        if n in ('FROM', 'TO', 'IF'): n += '_'  # Cocol's keywords
        if n not in names: names.append(n)
        out.append(n); i = j + 1
    else:
        out.append(prods[i]); i += 1
prods = ''.join(out)
m = re.search(r'\nCHARACTERS\n.*?\nIGNORE [^\n]*$', head, re.S)
toks = '\nTOKENS\n' + ''.join(f'  {n}\n' for n in names)
head = head[:m.start()] + toks
open(f, 'w', encoding='latin-1').write(head + 'PRODUCTIONS\n' + prods)
open(f + '.tokens', 'w').write('\n'.join(names) + '\n')
print(f, len(names), 'tokens')
