(* PicDump: the tokens of each picture in a troff document, as
   piclexdump prints them, for norm.py to compare *)
MODULE PicDump;
IMPORT Out, Args, PicS;
VAR s: PicS.Scanner; b: PicS.Buffer; t: PicS.Token; name: ARRAY 256 OF CHAR;
  k: ARRAY 16 OF CHAR; i: LONGINT; stop: BOOLEAN;
BEGIN
  IF Args.argc > 1 THEN
    Args.Get(1, name); b := PicS.OpenFile(name);
    IF b = NIL THEN Out.String("can't open "); Out.String(name); Out.Ln; HALT(2) END
  ELSE b := PicS.OpenInput()
  END;
  s := PicS.NewScanner(b);
  WHILE s.NextPicture() DO
    stop := FALSE;
    REPEAT
      t := s.Scan();
      IF ~s.fatal THEN
        PicS.KindName(t.kind, k);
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
    UNTIL (t.kind = PicS.EOFSym) OR stop
  END;
  IF s.fatal OR (s.anyerr = 1) THEN HALT(1) ELSIF s.anyerr = 2 THEN HALT(2) ELSIF s.anyerr = 3 THEN HALT(3)
  ELSIF s.anyerr = 4 THEN HALT(4) ELSIF s.anyerr > 4 THEN HALT(99) END
END PicDump.
