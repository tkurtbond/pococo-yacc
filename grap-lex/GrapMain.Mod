(* GrapMain: parse each graph of a troff document with the hand-written
   scanner; print each graph's line and whether it had a syntax error *)
MODULE GrapMain;
IMPORT Err, Args, GrapS, GrapP;
TYPE Errors = POINTER TO ErrorsDesc;
  ErrorsDesc = RECORD (GrapP.ErrorsDesc) END;
VAR p: GrapP.Parser; e: Errors; s: GrapS.Scanner; b: GrapS.Buffer; name, lib: ARRAY 256 OF CHAR;
  n, bad: LONGINT; t: GrapS.Token;
PROCEDURE (e: Errors) Error*(line, col, pos: LONGINT; msg: ARRAY OF CHAR);
BEGIN INC(e.count)
END Error;
BEGIN
  IF Args.argc > 1 THEN
    Args.Get(1, name); b := GrapS.OpenFile(name);
    IF b = NIL THEN Err.String("can't open "); Err.String(name); Err.Ln; HALT(2) END
  ELSE b := GrapS.OpenInput()
  END;
  lib := ""; IF Args.argc > 2 THEN Args.Get(2, lib) END;
  s := GrapS.NewScanner(b, lib); n := 0; bad := 0;
  WHILE s.NextGraph() DO
    INC(n);
    p := GrapP.NewParser(s);
    NEW(e); e.count := 0; e.fileName := NIL; p.errors := e; s.errors := e;
    p.Parse;
    REPEAT t := s.Scan() UNTIL t.kind = GrapS.EOFSym;  (*after an error, the rest of the graph*)
    IF s.fatal THEN Err.String("graph "); Err.Int(n, 0); Err.String(": fatal"); Err.Ln
    ELSIF e.count > 0 THEN INC(bad); Err.String("graph "); Err.Int(n, 0); Err.String(": syntax error"); Err.Ln END
  END;
  Err.String("graphs "); Err.Int(n, 0); Err.String(" with syntax errors "); Err.Int(bad, 0); Err.Ln
END GrapMain.
