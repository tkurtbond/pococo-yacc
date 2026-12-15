(* GrapDump file [grap.defines]: the tokens of each graph in a troff document, as
   graplexdump prints them, for normgrap.py to compare *)
MODULE GrapDump;
IMPORT Out, Args, GrapS;
VAR s: GrapS.Scanner; b: GrapS.Buffer; t: GrapS.Token; name, lib: ARRAY 256 OF CHAR;
  k: ARRAY 16 OF CHAR; i: LONGINT; stop: BOOLEAN;
BEGIN
  IF Args.argc > 1 THEN
    Args.Get(1, name); b := GrapS.OpenFile(name);
    IF b = NIL THEN Out.String("can't open "); Out.String(name); Out.Ln; HALT(2) END
  ELSE b := GrapS.OpenInput()
  END;
  lib := ""; IF Args.argc > 2 THEN Args.Get(2, lib) END;
  s := GrapS.NewScanner(b, lib);
  WHILE s.NextGraph() DO
    stop := FALSE;
    REPEAT
      t := s.Scan();
      IF ~s.fatal THEN
        GrapS.KindName(t.kind, k);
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
      END;
    UNTIL (t.kind = GrapS.EOFSym) OR stop
  END;
  IF s.fatal THEN HALT(1) END
END GrapDump.
