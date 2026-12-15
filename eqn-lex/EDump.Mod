(* EDump: the tokens of each equation in a troff document, for normeqn.py
   to compare with eqnlexdump's. Arguments: [-dXY] file *)
MODULE EDump;
IMPORT Out, Args, ES;
VAR s: ES.Scanner; b: ES.Buffer; t: ES.Token; name, opt: ARRAY 256 OF CHAR;
  k: ARRAY 16 OF CHAR; i: LONGINT; a: INTEGER;
BEGIN
  a := 1; opt := "";
  IF (Args.argc > 1) THEN Args.Get(1, opt); IF (opt[0] = "-") & (opt[1] = "d") THEN a := 2 ELSE opt := "" END END;
  IF Args.argc > a THEN
    Args.Get(a, name); b := ES.OpenFile(name);
    IF b = NIL THEN Out.String("can't open "); Out.String(name); Out.Ln; HALT(2) END
  ELSE b := ES.OpenInput()
  END;
  s := ES.NewScanner(b);
  IF opt # "" THEN s.SetDelims(opt[2], opt[3]) END;
  WHILE s.NextEquation() DO
    REPEAT
      t := s.Scan();
      IF ~s.fatal THEN
        ES.KindName(t.kind, k);
        Out.String("tok "); Out.String(k); Out.String(' "');
        i := 0;
        WHILE t.val[i] # 0X DO
          CASE t.val[i] OF
          | 0AX: Out.String("\n")
          | 9X: Out.String("\t")
          | "\": Out.String("\\")
          | '"': Out.String('\"')
          ELSE Out.Char(t.val[i])
          END;
          INC(i)
        END;
        Out.Char('"'); Out.Ln
      END
    UNTIL t.kind = ES.EOFSym
  END;
  IF s.fatal THEN HALT(1) ELSIF s.hang THEN HALT(124) END
END EDump.
