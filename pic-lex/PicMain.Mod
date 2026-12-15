(* PicMain: parse each picture of a troff document with the hand-written
   scanner; print each picture's line and whether it had a syntax error *)
MODULE PicMain;
IMPORT Err, Args, PicS, PicP;
TYPE Errors = POINTER TO ErrorsDesc;
  ErrorsDesc = RECORD (PicP.ErrorsDesc) END;
VAR p: PicP.Parser; e: Errors; s: PicS.Scanner; b: PicS.Buffer; name: ARRAY 256 OF CHAR;
  n, bad: LONGINT; t: PicS.Token;
PROCEDURE (e: Errors) Error*(line, col, pos: LONGINT; msg: ARRAY OF CHAR);
BEGIN INC(e.count)
END Error;
BEGIN
  IF Args.argc > 1 THEN
    Args.Get(1, name); b := PicS.OpenFile(name);
    IF b = NIL THEN Err.String("can't open "); Err.String(name); Err.Ln; HALT(2) END
  ELSE b := PicS.OpenInput()
  END;
  s := PicS.NewScanner(b); n := 0; bad := 0;
  WHILE s.NextPicture() DO
    INC(n);
    p := PicP.NewParser(s);
    NEW(e); e.count := 0; e.fileName := NIL; p.errors := e; s.errors := e;
    p.Parse;
    REPEAT t := s.Scan() UNTIL t.kind = PicS.EOFSym;  (*after an error, the rest of the picture*)
    IF s.fatal THEN Err.String("picture "); Err.Int(n, 0); Err.String(": fatal"); Err.Ln
    ELSIF e.count > 0 THEN INC(bad); Err.String("picture "); Err.Int(n, 0); Err.String(": syntax error"); Err.Ln END
  END;
  Err.String("pictures "); Err.Int(n, 0); Err.String(" with syntax errors "); Err.Int(bad, 0); Err.Ln
END PicMain.
