# mkscan.py X dir ATG [PART]: write dir/XS.Mod from lib/Frame.txt.
# The token kinds are the ATG's: EOF 0, the names under TOKENS from 1,
# maxT one past them. A name ending in _ (FROM_: FROM is Cocol's) is
# spelt without it in KindName and in the names the token-name scanner
# reads. With no PART, the scanner reads token names (the sentence
# tests). A PART file gives the hand-written scanner's sections, each
# after a line "%WHAT", "%IMPORTS", "%CONSTS", "%TYPES", "%VARS", "%BODY", "%INIT".
import sys, os, re
x, d, atg = sys.argv[1:4]
src = open(atg, encoding='latin-1').read()
toks = src[src.index('\nTOKENS\n') + 8:src.index('\nPRODUCTIONS\n')]
names = re.findall(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*$', toks, re.M)
consts = '  EOFSym* = 0;\n' + ''.join(f'  {n}Sym* = {i};\n' for i, n in enumerate(names, 1))
consts += f'  maxT* = {len(names) + 1}; noKind* = maxT;'
common = '''(* ---------- Token kinds ---------- *)

PROCEDURE Name(k: INTEGER; n: ARRAY OF CHAR);
BEGIN COPY(n, names[k])
END Name;

(*The name of token kind k: "EOF", the token's, or "?" for noKind*)
PROCEDURE KindName*(k: INTEGER; VAR s: ARRAY OF CHAR);
BEGIN
  IF (k >= 0) & (k < maxT) THEN COPY(names[k], s) ELSE COPY("?", s) END
END KindName;

'''
init = '  Name(0, "EOF");\n' + ''.join(f'  Name({i}, "{n.rstrip("_")}");\n' for i, n in enumerate(names, 1))
if len(sys.argv) > 4:
    part = open(sys.argv[4], encoding='latin-1').read()
    sec = dict(re.findall(r'^%(\w+)\n(.*?)(?=^%\w+\n|\Z)', part, re.S | re.M))
    what = sec.pop('WHAT').strip()
else:
    what = 'a scanner that reads token names, one kind for each'
    sec = {'IMPORTS': '', 'TYPES': '''  Scanner* = POINTER TO ScannerDesc;
  ScannerDesc* = RECORD
    buffer*: Buffer;
    errors*: Errors;
    tokens: Token;  (*tokens already peeked at; the first is a dummy*)
    pt: Token
  END;
''', 'VARS': '', 'INIT': '', 'BODY': '''(* ---------- Scanner ---------- *)

(*The next word of the input, its kind the name's, or noKind*)
PROCEDURE (s: Scanner) NextToken(): Token;
  VAR t: Token; ch: Char; w: ARRAY 64 OF CHAR; i: INTEGER;
BEGIN
  NEW(t); t.line := 1; t.col := 1;
  REPEAT ch := s.buffer.Read() UNTIL (ch = EOF) OR (ch > ORD(" "));
  t.pos := s.buffer.Pos() - 1;
  IF ch = EOF THEN t.kind := EOFSym; t.val := NewString("")
  ELSE
    i := 0;
    WHILE (ch # EOF) & (ch > ORD(" ")) DO
      IF i < LEN(w) - 1 THEN w[i] := CHR(ch); INC(i) END;
      ch := s.buffer.Read()
    END;
    w[i] := 0X; t.val := NewString(w);
    t.kind := noKind; i := 1;
    WHILE (i < maxT) & (t.kind = noKind) DO
      IF names[i] = w THEN t.kind := i END; INC(i)
    END
  END;
  RETURN t
END NextToken;

PROCEDURE (s: Scanner) Scan*(): Token;
BEGIN
  IF s.tokens.next = NIL THEN s.tokens := s.NextToken() ELSE s.tokens := s.tokens.next END;
  s.pt := s.tokens;
  RETURN s.tokens
END Scan;

PROCEDURE (s: Scanner) Peek*(): Token;
BEGIN
  IF s.pt.next = NIL THEN s.pt.next := s.NextToken() END;
  s.pt := s.pt.next;
  RETURN s.pt
END Peek;

PROCEDURE (s: Scanner) ResetPeek*;
BEGIN s.pt := s.tokens
END ResetPeek;

PROCEDURE NewScanner*(b: Buffer): Scanner;
  VAR s: Scanner;
BEGIN
  NEW(s); s.buffer := b; s.errors := NewErrors();
  NEW(s.tokens); s.pt := s.tokens;
  RETURN s
END NewScanner;
'''}
f = open('lib/Frame.txt', encoding='latin-1').read()
f = f.replace('%IMPORTS%', sec['IMPORTS'].strip())
f = f.replace('%CONSTS%', consts + '\n' + sec.get('CONSTS', '').rstrip('\n'))
f = f.replace('%TYPES%', sec['TYPES'].rstrip('\n'))
f = f.replace('%VARS%', 'VAR\n  names: ARRAY maxT OF ARRAY 16 OF CHAR;  (*KindName\'s*)\n' + sec['VARS'].rstrip('\n'))
f = f.replace('%BODY%', common + sec['BODY'].rstrip('\n') + '\n\nBEGIN\n' + init + sec.get('INIT', '').rstrip('\n'))
f = f.replace('%NAME%', x + 'S').replace('%WHAT%', what)
open(os.path.join(d, x + 'S.Mod'), 'w', encoding='latin-1').write(f)
