MODULE PorGrap;
(* scratch: poroff's GrapDump on one run, "porgrap [options] file" *)
IMPORT SYSTEM, RoffOut, RoffStrings, RoffReals, GrapLex, GrapMain, T := GrapTables;

TYPE Str = RoffStrings.String;

(* s quoted, as graplexdump's pstring writes it *)
PROCEDURE Quoted(s: Str);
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

(* yyparse's stand-in: the graph's tokens, to its ".G2" or the input's
   end *)
PROCEDURE Dump;
VAR t: INTEGER; g: ARRAY 64 OF CHAR;
BEGIN
  REPEAT
    t := GrapLex.Lex();
    RoffOut.String("tok "); RoffOut.Int(t);
    CASE t OF
    | T.PIC, T.GRAPH, T.THENTOK, T.ELSETOK, T.DOSTR, T.STRING:
      RoffOut.Char(" "); Quoted(GrapLex.lval.p)
    | T.NUMBER:
      RoffReals.G(GrapLex.lval.f, g);
      RoffOut.Char(" "); RoffOut.String(g); RoffOut.Char(" ");
      Bits(GrapLex.lval.f)
    | T.NAME, T.VARNAME, T.DEFNAME:
      RoffOut.Char(" "); Quoted(GrapLex.lval.op.name)
    | T.LINE, T.CIRCLE, T.DRAW, T.NEWTOK, T.PLOT, T.SIDE, T.UP, T.DOWN,
      T.ACROSS, T.HEIGHT, T.WIDTH, T.RADIUS, T.INVIS, T.DOT, T.DASH,
      T.SOLID, T.JUST, T.SIZETOK, T.FROM, T.TOTOK, T.BYTOK, T.AT,
      T.WITHTOK, T.INTOK, T.OUT, T.OFF, GrapLex.Eof:
      RoffOut.Char(" "); RoffOut.Int(GrapLex.lval.i)
    ELSE
      IF (t > 0) & (t < 256) THEN
        RoffOut.Char(" "); RoffOut.Int(GrapLex.lval.i)
      END
    END;
    RoffOut.Ln
  UNTIL t <= 0
END Dump;

BEGIN
  GrapMain.libDefines := RoffStrings.New("@DEFINES@");
  GrapMain.parse := Dump;
  GrapMain.Run("grap", 4242)
END PorGrap.
