(* EMain: parse each equation of a troff document with the hand-written
   scanner; print which had a syntax error. Arguments: [-dXY] file *)
MODULE EMain;
IMPORT Err, Args, ES, EP;
TYPE Errors = POINTER TO ErrorsDesc;
  ErrorsDesc = RECORD (EP.ErrorsDesc) END;
VAR p: EP.Parser; e: Errors; s: ES.Scanner; b: ES.Buffer; name, opt: ARRAY 256 OF CHAR;
  n, bad: LONGINT; a: INTEGER; t: ES.Token;
PROCEDURE (e: Errors) Error*(line, col, pos: LONGINT; msg: ARRAY OF CHAR);
BEGIN INC(e.count)
END Error;
BEGIN
  a := 1; opt := "";
  IF (Args.argc > 1) THEN Args.Get(1, opt); IF (opt[0] = "-") & (opt[1] = "d") THEN a := 2 ELSE opt := "" END END;
  IF Args.argc > a THEN
    Args.Get(a, name); b := ES.OpenFile(name);
    IF b = NIL THEN Err.String("can't open "); Err.String(name); Err.Ln; HALT(2) END
  ELSE b := ES.OpenInput()
  END;
  s := ES.NewScanner(b); n := 0; bad := 0;
  IF opt # "" THEN s.SetDelims(opt[2], opt[3]) END;
  WHILE s.NextEquation() DO
    INC(n);
    p := EP.NewParser(s);
    NEW(e); e.count := 0; e.fileName := NIL; p.errors := e; s.errors := e;
    p.Parse;
    REPEAT t := s.Scan() UNTIL t.kind = ES.EOFSym;  (*after an error, the rest of the equation*)
    IF s.fatal THEN Err.String("equation "); Err.Int(n, 0); Err.String(": fatal"); Err.Ln
    ELSIF e.count > 0 THEN INC(bad); Err.String("equation "); Err.Int(n, 0); Err.String(": syntax error"); Err.Ln END
  END;
  Err.String("equations "); Err.Int(n, 0); Err.String(" with syntax errors "); Err.Int(bad, 0); Err.Ln
END EMain.
