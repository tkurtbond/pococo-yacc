# fixres.py: after conv.py, make the resolvers test token kinds, not names
for f, ne in (('pic/Pic.ATG', 'NEQ'), ('grap/Grap.ATG', 'NE')):
    s = open(f, encoding='latin-1').read()
    old = s[s.index('  PROCEDURE NoRel;'):s.index('END NoRel;')]
    new = f'''  PROCEDURE NoRel;
    VAR k: INTEGER;
  BEGIN
    k := la.kind;
    IF (k = GTSym) OR (k = LTSym) OR (k = LESym) OR (k = GESym)
       OR (k = EQSym) OR (k = {ne}Sym) THEN SemErr("nonassociative")
    END
  '''
    s = s.replace(old, new)
    s = s.replace('''  PROCEDURE NextIs(a, b: ARRAY OF CHAR): BOOLEAN;
    VAR x: PicS.Token;
  BEGIN
    scanner.ResetPeek; x := scanner.Peek();
    RETURN (la.val^ = a) & (x.val^ = b)''', '''  PROCEDURE NextIs(a, b: INTEGER): BOOLEAN;
    VAR x: PicS.Token;
  BEGIN
    scanner.ResetPeek; x := scanner.Peek();
    RETURN (la.kind = a) & (x.kind = b)''')
    s = s.replace('NextIs("PLACENAME", "COLON")', 'NextIs(PLACENAMESym, COLONSym)')
    s = s.replace('NextIs("VARNAME", "ASSIGN")', 'NextIs(VARNAMESym, ASSIGNSym)')
    s = s.replace('(la.val^ = "BETWEEN")', '(la.kind = BETWEENSym)')
    s = s.replace('on token names.', 'on named tokens.')
    open(f, 'w', encoding='latin-1').write(s)
s = open('eqn/E.ATG', encoding='latin-1').read().replace('on token names.', 'on named tokens.')
open('eqn/E.ATG', 'w', encoding='latin-1').write(s)
