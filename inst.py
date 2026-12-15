# inst.py X dir: print "tok NAME" in XP.Mod's Get, and write XMain.Mod
import sys, os
x, d = sys.argv[1], sys.argv[2]
p = os.path.join(d, x + 'P.Mod')
s = open(p, encoding='latin-1').read()
old = 't := la; la := scanner.Scan();'
assert s.count(old) == 1
s = s.replace(old, old + ' IF la.kind = 0 THEN Out.String("tok EOF") ELSE Out.String("tok "); Out.String(la.val^) END; Out.Ln;')
open(p, 'w', encoding='latin-1').write(s)
m = f'''MODULE {x}Main;
IMPORT Out, {x}S, {x}P;
TYPE Errors = POINTER TO ErrorsDesc;
  ErrorsDesc = RECORD ({x}P.ErrorsDesc) END;
VAR p: {x}P.Parser; e: Errors;
PROCEDURE (e: Errors) Error*(line, col, pos: LONGINT; msg: ARRAY OF CHAR);
BEGIN Out.String("syntax error"); Out.Ln; INC(e.count)
END Error;
BEGIN
  p := {x}P.NewParser({x}S.NewScanner({x}S.OpenInput()));
  NEW(e); e.count := 0; e.fileName := NIL; p.errors := e; p.scanner.errors := e;
  p.Parse
END {x}Main.
'''
open(os.path.join(d, x + 'Main.Mod'), 'w', encoding='latin-1').write(m)
