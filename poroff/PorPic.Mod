MODULE PorPic;
(* scratch: poroff's PicDump on one document, "porpic [-S] file", no parent/child *)
IMPORT SYSTEM, RoffOut, RoffDiag, RoffArgs, RoffStrings, RoffInput,
  RoffReals, UnixErrors, PicInput, PicLex, PicObj, PicMain,
  T := PicTables;

(* s quoted, as piclexdump's pstring writes it *)
PROCEDURE Quoted(s: RoffStrings.String);
VAR i: LONGINT;
BEGIN
  RoffOut.Char('"');
  i := 0;
  WHILE s[i] # 0X DO
    IF s[i] = 0AX THEN RoffOut.String("\n")
    ELSIF s[i] = 09X THEN RoffOut.String("\t")
    ELSIF (s[i] = "\") OR (s[i] = '"') THEN
      RoffOut.Char("\"); RoffOut.Char(s[i])
    ELSE RoffOut.Char(s[i])
    END;
    INC(i)
  END;
  RoffOut.Char('"')
END Quoted;

(* x's 64 bits, as 16 hex digits *)
PROCEDURE Bits(x: LONGREAL);
VAR b: HUGEINT; k, d: INTEGER;
BEGIN
  b := SYSTEM.VAL(HUGEINT, x);
  FOR k := 15 TO 0 BY -1 DO
    d := SHORT(ASH(b, -4 * k) MOD 16);
    IF d < 10 THEN RoffOut.Char(CHR(ORD("0") + d))
    ELSE RoffOut.Char(CHR(ORD("a") + d - 10))
    END
  END
END Bits;

(* yyparse's stand-in: the picture's tokens, to its end or an error's *)
PROCEDURE Dump;
VAR t: INTEGER; g: ARRAY 64 OF CHAR;
BEGIN
  REPEAT
    t := PicLex.Lex();
    RoffOut.String("tok "); RoffOut.Int(t);
    CASE t OF
    | T.TROFF, T.TEXT, T.VARNAME, T.PLACENAME, T.DOSTR, T.THENSTR,
      T.ELSESTR:
      RoffOut.Char(" "); Quoted(PicLex.lval.p)
    | T.NUMBER:
      RoffReals.G(PicLex.lval.f, g);
      RoffOut.Char(" "); RoffOut.String(g); RoffOut.Char(" ");
      Bits(PicLex.lval.f)
    | T.DEFNAME:
      RoffOut.Char(" "); Quoted(PicLex.lval.st.name)
    | T.CORNER, T.ATTR, T.DIR, T.TEXTATTR, T.HEAD, T.NTH:
      RoffOut.Char(" "); RoffOut.Int(PicLex.lval.i)
    ELSE
      (* a byte above 127 is a negative token too, maybe before any
         .PE was read *)
      IF (t < 0) & (PicLex.peString # NIL) THEN
        RoffOut.Char(" "); Quoted(PicLex.peString)
      END
    END;
    RoffOut.Ln
  UNTIL t <= 0
END Dump;

PROCEDURE Main;
VAR path: RoffStrings.String; r: RoffInput.Reader; err: UnixErrors.Error; k: INTEGER;
BEGIN
  RoffDiag.SetName("pic");
  k := 1; path := RoffArgs.Get(1);
  IF (path[0] = "-") & (path[1] = "S") THEN PicInput.sflag := TRUE; k := 2 END;
  path := RoffArgs.Get(k);
  PicInput.dbg := 0;
  PicObj.SetDefaults;
  PicInput.Start(4242);
  IF ~RoffInput.Open(path^, r, err) THEN
    RoffDiag.Begin; RoffDiag.String("can't open "); RoffDiag.String(path^);
    RoffDiag.End; RoffDiag.Exit(1)
  END;
  PicInput.SetInput(r, path);
  PicMain.parse := Dump;
  PicMain.GetData;
  RoffInput.Close(r);
  RoffDiag.Exit(PicMain.anyerr)
END Main;

BEGIN Main
END PorPic.
