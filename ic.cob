       >>SOURCE FORMAT FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. ICINTERP.
*> COBOL implementation of a faithful C-INTERCAL subset.
*> Semantics sourced from ref/oracle-src (parser.y, lexer.l, cesspool.c,
*> perpet.c, ick.txi) and differential-tested against ref/oracle-src/ick.
*> Unsupported constructs abort with ICL088I and are listed in SPEC.md.

ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRC-FILE ASSIGN TO WS-FILENAME
        ORGANIZATION IS LINE SEQUENTIAL
        FILE STATUS IS WS-FSTAT.

DATA DIVISION.
FILE SECTION.
FD SRC-FILE.
01 SRC-REC PIC X(4096).

WORKING-STORAGE SECTION.
01 WS-FILENAME   PIC X(200).
01 WS-ARG        PIC X(200).
01 WS-FSTAT      PIC XX.
01 WS-EOF        PIC X VALUE 'N'.
01 WS-LINE       PIC X(4096).
01 WS-COL        PIC 9(5) COMP-5.
01 WS-LINELEN    PIC 9(5) COMP-5.
01 WS-CONST-OVF  PIC X VALUE 'N'.
01 WS-WORDFULL   PIC X VALUE 'N'.
01 WS-LABELBAD   PIC X VALUE 'N'.
01 WS-LINENO     PIC 9(6) COMP-5 VALUE 0.

01 WS-NTOK       PIC 9(6) COMP-5 VALUE 0.
01 WS-TOK.
   05 TK OCCURS 40000 TIMES.
      10 TK-KIND   PIC X.
      10 TK-CLS    PIC X.
      10 TK-NUM    PIC 9(10) COMP-5.
      10 TK-TXT    PIC X(12).
      10 TK-LINE   PIC 9(6) COMP-5.

01 WS-NST        PIC 9(5) COMP-5 VALUE 0.
01 WS-ST.
   05 ST OCCURS 4000 TIMES.
      10 ST-LAB    PIC 9(5) COMP-5.
      10 ST-LAB2   PIC 9(5) COMP-5.
      10 ST-KIND   PIC XX.
      10 ST-PLEASE PIC X.
      10 ST-ABST   PIC X.
      10 ST-LCLS   PIC X.
      10 ST-LIDX   PIC 9(3) COMP-5.
      10 ST-OS     PIC 9(6) COMP-5.
      10 ST-OE     PIC 9(6) COMP-5.
      10 ST-LINE   PIC 9(6) COMP-5.

01 WS-NOP        PIC 9(6) COMP-5 VALUE 0.
01 WS-OPS.
   05 OP OCCURS 60000 TIMES.
      10 OP-K      PIC XX.
      10 OP-V      PIC 9(3) COMP-5.
      10 OP-W      PIC 9 COMP-5.

01 WS-REG-S      PIC 9(5) COMP-5 OCCURS 4096 TIMES.
01 WS-REG-T      PIC 9(10) COMP-5 OCCURS 4096 TIMES.
01 WS-STK.
   05 SK OCCURS 128 TIMES.
      10 SK-V      PIC 9(10) COMP-5.
      10 SK-W      PIC 9 COMP-5.
01 WS-SP         PIC 9(4) COMP-5.

01 WS-P          PIC 9(6) COMP-5.
01 WS-W          PIC 9 COMP-5.
01 WS-OPCH       PIC X.
01 WS-UOPCH      PIC X.
01 WS-TMP        PIC 9(10) COMP-5.
01 WS-CLSC       PIC X.
01 WS-WORD       PIC X(12).
01 WS-WLEN       PIC 99 COMP-5.
01 WS-ELV        PIC 9(3) COMP-5 VALUE 0.
01 WS-EX.
   05 WS-EX-LVL OCCURS 24 TIMES.
      10 WS-EX-NOPS PIC 99 COMP-5.
      10 WS-EX-OPS  PIC X OCCURS 64 TIMES.
01 WS-K2         PIC S9(3) COMP-5.
01 WS-GSTK       PIC X(32).
01 WS-GDEPTH     PIC 99 COMP-5.

01 WS-PC         PIC 9(5) COMP-5.
01 WS-RSP        PIC 9(4) COMP-5.
01 WS-RSTK       PIC 9(5) COMP-5 OCCURS 128 TIMES.
01 WS-NSTEP      PIC 9(9) COMP-5 VALUE 0.
01 WS-J          PIC S9(6) COMP-5.
01 WS-NOINC      PIC X.
01 WS-LBL        PIC 9(5) COMP-5.
01 WS-FOUND      PIC X.
01 WS-R          PIC 9(10) COMP-5.
01 WS-S          PIC 9(10) COMP-5.
01 WS-GU         PIC X VALUE 'N'.
01 WS-VARLIM     PIC 9(5) COMP-5 VALUE 4096.
01 WS-MATCH      PIC 9(5) COMP-5.

01 WS-FATAL      PIC X VALUE 'N'.
01 WS-E-CODE     PIC 9(3) COMP-5.
01 WS-E-MSG      PIC X(72).
01 WS-E-LINE     PIC 9(6) COMP-5.
01 WS-E-CODE-ED  PIC 9(3).
01 WS-EDNUM     PIC Z(6)9.

01 WS-ROMNUM     PIC X(48).
01 WS-ROMOVB     PIC X(48).
01 WS-RPOS       PIC 99 COMP-5.
01 WS-DIGIT      PIC 99 COMP-5.
01 WS-DPOS       PIC 99 COMP-5.
01 WS-K          PIC S9(3) COMP-5.
01 WS-CNTT       PIC 99 COMP-5.
01 WS-VAL        PIC 9(10) COMP-5.
01 WS-GL.
   05 WS-GL-ENT PIC X(4) OCCURS 10 TIMES.
01 WS-OV.
   05 WS-OV-ENT PIC X(4) OCCURS 10 TIMES.
01 WS-TB.
   05 WS-TB-CNT PIC 99 COMP-5 OCCURS 10 TIMES.
01 WS-TB2.
   05 WS-TB-ROW OCCURS 10 TIMES.
      10 WS-TB-COL PIC 99 COMP-5 OCCURS 5 TIMES.
01 WS-ROMLEN     PIC 99 COMP-5.
01 WS-ZERO-OUT   PIC X(2) VALUE X"5F0A".

01 WS-DUMP       PIC X(4).
01 WS-POLIT      PIC 9(5) COMP-5 VALUE 0.
01 WS-NREAL      PIC 9(5) COMP-5 VALUE 0.
01 WS-A          PIC 9(10) COMP-5.
01 WS-B          PIC 9(10) COMP-5.
01 WS-C          PIC 9(10) COMP-5.
01 WS-BIT1       PIC 9 COMP-5.
01 WS-BIT2       PIC 9 COMP-5.
01 WS-I          PIC S9(4) COMP-5.
01 WS-I2         PIC S9(4) COMP-5.
01 WS-WID1       PIC 9 COMP-5.
01 WS-WID2       PIC 9 COMP-5.
01 WS-WID3       PIC 9 COMP-5.
01 WS-RV         PIC 9(10) COMP-5.
01 WS-RW         PIC 9 COMP-5.
01 WS-POW2       PIC 9(10) COMP-5.
01 WS-POW2B      PIC 9(10) COMP-5.

PROCEDURE DIVISION.
MAIN-PARA.
    PERFORM INIT-TABLES
    ACCEPT WS-ARG FROM ARGUMENT-VALUE
    MOVE FUNCTION TRIM(WS-ARG) TO WS-FILENAME
    IF WS-FILENAME = SPACES
        DISPLAY "USAGE: icinterp SOURCE.i"
        MOVE 64 TO RETURN-CODE
        STOP RUN
    END-IF
    OPEN INPUT SRC-FILE
    IF WS-FSTAT NOT = "00"
        DISPLAY "ICINTERP: CANNOT OPEN " FUNCTION TRIM(WS-FILENAME)
        MOVE 66 TO RETURN-CODE
        STOP RUN
    END-IF
    PERFORM UNTIL WS-EOF = 'Y'
        READ SRC-FILE
            AT END MOVE 'Y' TO WS-EOF
            NOT AT END
                ADD 1 TO WS-LINENO
                MOVE SRC-REC TO WS-LINE
                PERFORM TOKENIZE-LINE
        END-READ
    END-PERFORM
    CLOSE SRC-FILE
    ACCEPT WS-DUMP FROM ENVIRONMENT "ICDUMP"
    IF WS-DUMP NOT = SPACES
        PERFORM DUMP-TOKENS
    END-IF
    PERFORM COMPILE-PROGRAM
    IF WS-DUMP NOT = SPACES
        PERFORM DUMP-STMTS
    END-IF
    IF WS-FATAL = 'N'
        PERFORM EXECUTE-PROGRAM
    END-IF
    IF WS-FATAL = 'Y'
        PERFORM REPORT-ERROR
    END-IF
    STOP RUN.

INIT-TABLES.
    MOVE "IIVX" TO WS-GL-ENT(1)
    MOVE "XXLC" TO WS-GL-ENT(2)
    MOVE "CCDM" TO WS-GL-ENT(3)
    MOVE "MIVX" TO WS-GL-ENT(4)
    MOVE "XXLC" TO WS-GL-ENT(5)
    MOVE "CCDM" TO WS-GL-ENT(6)
    MOVE "Mivx" TO WS-GL-ENT(7)
    MOVE "xxlc" TO WS-GL-ENT(8)
    MOVE "ccdm" TO WS-GL-ENT(9)
    MOVE "mivx" TO WS-GL-ENT(10)
    MOVE "    " TO WS-OV-ENT(1)
    MOVE "    " TO WS-OV-ENT(2)
    MOVE "    " TO WS-OV-ENT(3)
    MOVE " ___" TO WS-OV-ENT(4)
    MOVE "____" TO WS-OV-ENT(5)
    MOVE "____" TO WS-OV-ENT(6)
    MOVE "_   " TO WS-OV-ENT(7)
    MOVE "    " TO WS-OV-ENT(8)
    MOVE "    " TO WS-OV-ENT(9)
    MOVE " ___" TO WS-OV-ENT(10)
    MOVE 0 TO WS-TB-CNT(1)
    MOVE 1 TO WS-TB-CNT(2)
    MOVE 2 TO WS-TB-CNT(3)
    MOVE 3 TO WS-TB-CNT(4)
    MOVE 2 TO WS-TB-CNT(5)
    MOVE 1 TO WS-TB-CNT(6)
    MOVE 2 TO WS-TB-CNT(7)
    MOVE 3 TO WS-TB-CNT(8)
    MOVE 4 TO WS-TB-CNT(9)
    MOVE 2 TO WS-TB-CNT(10)
    MOVE 0 TO WS-TB-COL(2, 1)
    MOVE 0 TO WS-TB-COL(3, 1)
    MOVE 0 TO WS-TB-COL(3, 2)
    MOVE 0 TO WS-TB-COL(4, 1)
    MOVE 0 TO WS-TB-COL(4, 2)
    MOVE 0 TO WS-TB-COL(4, 3)
    MOVE 1 TO WS-TB-COL(5, 1)
    MOVE 2 TO WS-TB-COL(5, 2)
    MOVE 2 TO WS-TB-COL(6, 1)
    MOVE 2 TO WS-TB-COL(7, 1)
    MOVE 1 TO WS-TB-COL(7, 2)
    MOVE 2 TO WS-TB-COL(8, 1)
    MOVE 1 TO WS-TB-COL(8, 2)
    MOVE 1 TO WS-TB-COL(8, 3)
    MOVE 2 TO WS-TB-COL(9, 1)
    MOVE 1 TO WS-TB-COL(9, 2)
    MOVE 1 TO WS-TB-COL(9, 3)
    MOVE 1 TO WS-TB-COL(9, 4)
    MOVE 1 TO WS-TB-COL(10, 1)
    MOVE 3 TO WS-TB-COL(10, 2).

*> ============================================================= TOKENIZER
TOKENIZE-LINE.
    *> GnuCOBOL line-sequential delivers an oversized record in chunks; a full
    *> 4096-byte record means the source line was split and cannot be tokenised
    *> safely, so refuse it instead of silently cutting a token in half.
    IF WS-LINE(4096:1) NOT = SPACE
        MOVE 87 TO WS-E-CODE
        MOVE "SOURCE LINE TOO LONG (4096 BYTES)" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE 1 TO WS-COL
    PERFORM VARYING WS-LINELEN FROM 4096 BY -1
            UNTIL WS-LINELEN < 1 OR WS-LINE(WS-LINELEN:1) NOT = SPACE
        CONTINUE
    END-PERFORM
    IF WS-LINELEN < 1
        MOVE 0 TO WS-LINELEN
    END-IF
    PERFORM UNTIL WS-COL > WS-LINELEN OR WS-FATAL = 'Y'
        EVALUATE WS-LINE(WS-COL:1)
            WHEN SPACE
                ADD 1 TO WS-COL
            WHEN X"09"
                *> TAB is padding in the reference lexer
                ADD 1 TO WS-COL
            WHEN LOW-VALUE
                MOVE WS-LINELEN TO WS-COL
                ADD 1 TO WS-COL
            WHEN OTHER
                PERFORM SCAN-TOKEN
        END-EVALUATE
    END-PERFORM.

SCAN-TOKEN.
    IF WS-NTOK >= 39999
        MOVE 87 TO WS-E-CODE
        MOVE "PROGRAM TOO LARGE FOR INTERPRETER (TOKEN TABLE)" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    EVALUATE WS-LINE(WS-COL:1)
        WHEN '0' THRU '9'
            PERFORM TKN-NUMBERS
            PERFORM PUT-NUM
        WHEN '#'
            ADD 1 TO WS-COL
            IF WS-COL <= WS-LINELEN AND WS-LINE(WS-COL:1) >= '0'
                            AND WS-LINE(WS-COL:1) <= '9'
                PERFORM TKN-NUMBERS
                PERFORM PUT-CONST
            ELSE
                MOVE '#' TO WS-CLSC
                PERFORM PUT-CLASSC
            END-IF
        WHEN '.'
            PERFORM TKN-VAR
        WHEN ':'
            PERFORM TKN-VAR
        WHEN ','
            PERFORM TKN-VAR
        WHEN ';'
            PERFORM TKN-VAR
        WHEN '('
            PERFORM TKN-LABEL
        WHEN '<'
            PERFORM TKN-GETS
        WHEN '$'
            PERFORM PUT-OP
        WHEN '~'
            PERFORM PUT-OP
        WHEN '&'
            PERFORM PUT-OP
        WHEN '?'
            PERFORM PUT-OP
        WHEN 'V'
            PERFORM PUT-OP
        WHEN '+'
            PERFORM PUT-PLUS
        WHEN ''''
            PERFORM PUT-GROUP
        WHEN '"'
            PERFORM PUT-GROUP
        WHEN 'A' THRU 'Z'
            PERFORM TKN-WORD-UPPER
        WHEN 'a' THRU 'z'
            PERFORM TKN-WORD-ANY
        WHEN OTHER
            PERFORM PUT-BAD
    END-EVALUATE.

TKN-NUMBERS.
    MOVE 0 TO WS-TMP
    MOVE 'N' TO WS-CONST-OVF
    PERFORM UNTIL WS-COL > WS-LINELEN
              OR WS-LINE(WS-COL:1) < '0' OR WS-LINE(WS-COL:1) > '9'
        IF WS-TMP > 429496729
            MOVE 'Y' TO WS-CONST-OVF
        ELSE
            COMPUTE WS-TMP = WS-TMP * 10
                  + (FUNCTION ORD(WS-LINE(WS-COL:1)) - FUNCTION ORD('0'))
            IF WS-TMP > 4294967295
                MOVE 'Y' TO WS-CONST-OVF
            END-IF
        END-IF
        ADD 1 TO WS-COL
    END-PERFORM.

TKN-VAR.
    MOVE 'N' TO WS-CONST-OVF
    MOVE WS-LINE(WS-COL:1) TO WS-CLSC
    ADD 1 TO WS-COL
    MOVE 0 TO WS-TMP
    MOVE 0 TO WS-WLEN
    PERFORM UNTIL WS-COL > WS-LINELEN
              OR WS-LINE(WS-COL:1) < '0' OR WS-LINE(WS-COL:1) > '9'
        COMPUTE WS-TMP = WS-TMP * 10
              + (FUNCTION ORD(WS-LINE(WS-COL:1)) - FUNCTION ORD('0'))
        ADD 1 TO WS-WLEN
        ADD 1 TO WS-COL
    END-PERFORM
    IF WS-WLEN = 0
        PERFORM PUT-CLASSC
    ELSE
        PERFORM PUT-VAR
    END-IF.

TKN-GETS.
    ADD 1 TO WS-COL
    IF WS-COL > WS-LINELEN OR WS-LINE(WS-COL:1) NOT = '-'
        PERFORM PUT-BAD
        EXIT PARAGRAPH
    END-IF
    ADD 1 TO WS-COL
    ADD 1 TO WS-NTOK
    MOVE 'K' TO TK-KIND(WS-NTOK)
    MOVE "<-" TO TK-TXT(WS-NTOK)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK).

TKN-LABEL.
    ADD 1 TO WS-COL
    MOVE 0 TO WS-TMP
    MOVE 0 TO WS-WLEN
    PERFORM UNTIL WS-COL > WS-LINELEN
              OR WS-LINE(WS-COL:1) < '0' OR WS-LINE(WS-COL:1) > '9'
        COMPUTE WS-TMP = WS-TMP * 10
              + (FUNCTION ORD(WS-LINE(WS-COL:1)) - FUNCTION ORD('0'))
        ADD 1 TO WS-WLEN
        ADD 1 TO WS-COL
    END-PERFORM
    IF WS-COL > WS-LINELEN OR WS-LINE(WS-COL:1) NOT = ')'
        MOVE 87 TO WS-E-CODE
        MOVE "MALFORMED STATEMENT LABEL" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    ADD 1 TO WS-COL
    IF WS-TMP > 65535 OR WS-CONST-OVF = 'Y'
        MOVE 197 TO WS-E-CODE
        MOVE "SO!  65535 LABELS AREN'T ENOUGH FOR YOU?" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    PERFORM PUT-LABEL.

TKN-WORD-UPPER.
    MOVE SPACES TO WS-WORD
    MOVE 0 TO WS-WLEN
    MOVE 'N' TO WS-WORDFULL
    PERFORM UNTIL WS-COL > WS-LINELEN
              OR WS-LINE(WS-COL:1) < 'A' OR WS-LINE(WS-COL:1) > 'Z'
        IF WS-WLEN < 12
            ADD 1 TO WS-WLEN
            MOVE WS-LINE(WS-COL:1) TO WS-WORD(WS-WLEN:1)
        ELSE
            MOVE 'Y' TO WS-WORDFULL
        END-IF
        ADD 1 TO WS-COL
    END-PERFORM
    PERFORM PUT-WORD.

*> C-INTERCAL's lexer matches keywords in uppercase only; lowercase text never
*> forms a statement (it becomes a splattered no-op).
TKN-WORD-ANY.
    PERFORM UNTIL WS-COL > WS-LINELEN
              OR ((WS-LINE(WS-COL:1) < 'A' OR WS-LINE(WS-COL:1) > 'Z')
              AND (WS-LINE(WS-COL:1) < 'a' OR WS-LINE(WS-COL:1) > 'z'))
              AND WS-LINE(WS-COL:1) NOT = '.'
        ADD 1 TO WS-COL
    END-PERFORM
    ADD 1 TO WS-NTOK
    MOVE 'T' TO TK-KIND(WS-NTOK)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK).

PUT-NUM.
    ADD 1 TO WS-NTOK
    MOVE 'N' TO TK-KIND(WS-NTOK)
    MOVE SPACE TO TK-CLS(WS-NTOK)
    MOVE WS-TMP TO TK-NUM(WS-NTOK)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK).

PUT-CONST.
    ADD 1 TO WS-NTOK
    MOVE 'N' TO TK-KIND(WS-NTOK)
    MOVE '#' TO TK-CLS(WS-NTOK)
    MOVE WS-TMP TO TK-NUM(WS-NTOK)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK).

PUT-VAR.
    ADD 1 TO WS-NTOK
    MOVE 'V' TO TK-KIND(WS-NTOK)
    MOVE WS-CLSC TO TK-CLS(WS-NTOK)
    MOVE WS-TMP TO TK-NUM(WS-NTOK)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK).

PUT-CLASSC.
    ADD 1 TO WS-NTOK
    MOVE 'C' TO TK-KIND(WS-NTOK)
    MOVE WS-CLSC TO TK-CLS(WS-NTOK)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK).

PUT-OP.
    ADD 1 TO WS-NTOK
    MOVE 'O' TO TK-KIND(WS-NTOK)
    MOVE WS-LINE(WS-COL:1) TO TK-TXT(WS-NTOK)(1:1)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK)
    ADD 1 TO WS-COL.

PUT-PLUS.
    ADD 1 TO WS-NTOK
    MOVE 'P' TO TK-KIND(WS-NTOK)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK)
    ADD 1 TO WS-COL.

PUT-GROUP.
    ADD 1 TO WS-NTOK
    MOVE 'G' TO TK-KIND(WS-NTOK)
    MOVE WS-LINE(WS-COL:1) TO TK-TXT(WS-NTOK)(1:1)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK)
    ADD 1 TO WS-COL.

PUT-BAD.
    ADD 1 TO WS-NTOK
    MOVE 'X' TO TK-KIND(WS-NTOK)
    MOVE WS-LINE(WS-COL:1) TO TK-TXT(WS-NTOK)(1:1)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK)
    ADD 1 TO WS-COL.

PUT-LABEL.
    ADD 1 TO WS-NTOK
    MOVE 'L' TO TK-KIND(WS-NTOK)
    MOVE WS-TMP TO TK-NUM(WS-NTOK)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK).

PUT-WORD.
    ADD 1 TO WS-NTOK
    MOVE 'K' TO TK-KIND(WS-NTOK)
    MOVE WS-WORD TO TK-TXT(WS-NTOK)
    MOVE WS-LINENO TO TK-LINE(WS-NTOK).

*> ============================================================== COMPILER
DUMP-TOKENS.
    PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-NTOK
        MOVE TK-LINE(WS-J) TO WS-EDNUM
        DISPLAY "TOK " WS-J " LINE " FUNCTION TRIM(WS-EDNUM)
                " KIND " TK-KIND(WS-J) " CLS " TK-CLS(WS-J)
                " NUM " TK-NUM(WS-J) " TXT [" FUNCTION TRIM(TK-TXT(WS-J)) "]"
                UPON STDERR
    END-PERFORM.

DUMP-STMTS.
    PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-NST
        DISPLAY "STMT " WS-J " kind=[" ST-KIND(WS-J) "] lab=" ST-LAB(WS-J)
                " lab2=" ST-LAB2(WS-J) " abst=" ST-ABST(WS-J) UPON STDERR
    END-PERFORM.

COMPILE-PROGRAM.
    MOVE 1 TO WS-P
    MOVE 0 TO WS-GDEPTH
    PERFORM UNTIL WS-P > WS-NTOK OR WS-FATAL = 'Y'
        PERFORM PARSE-COMMAND
    END-PERFORM
    IF WS-FATAL = 'N'
        PERFORM POLITENESS-CHECK
    END-IF
    IF WS-FATAL = 'N'
        PERFORM VALIDATE-LABELS
    END-IF.

*> ick resolves labels at compile time: NEXT to a missing label is ICL129,
*> ABSTAIN/REINSTATE to a missing label is ICL139, COME FROM to a missing label
*> is ICL444, and two COME FROMs to the same label are ICL555.
VALIDATE-LABELS.
    IF WS-NST = 0
        MOVE 778 TO WS-E-CODE
        MOVE "UNEXPLAINED COMPILER BUG" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    *> duplicate labels: ICL182 (perpet.c checklabel)
    PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-NST OR WS-FATAL = 'Y'
        IF ST-LAB(WS-J) NOT = 0
            COMPUTE WS-I = WS-J + 1
            PERFORM VARYING WS-I FROM WS-I BY 1
                    UNTIL WS-I > WS-NST OR WS-FATAL = 'Y'
                IF ST-LAB(WS-I) = ST-LAB(WS-J)
                    MOVE 182 TO WS-E-CODE
                    MOVE "YOU MUST LIKE THIS LABEL A LOT!" TO WS-E-MSG
                    PERFORM FAIL
                END-IF
            END-PERFORM
        END-IF
    END-PERFORM
    PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-NST OR WS-FATAL = 'Y'
        EVALUATE ST-KIND(WS-J)
            WHEN "NX"
                PERFORM FIND-STMT-BY-LABEL
                IF WS-FOUND = 'N'
                    MOVE 129 TO WS-E-CODE
                    MOVE "PROGRAM HAS GOTTEN LOST" TO WS-E-MSG
                    PERFORM FAIL
                END-IF
            WHEN "AB"
                IF ST-LAB2(WS-J) NOT = 0
                    PERFORM FIND-STMT-BY-LABEL
                ELSE
                    MOVE 'Y' TO WS-FOUND
                END-IF
                IF WS-FOUND = 'N'
                    MOVE 139 TO WS-E-CODE
                    MOVE "I WASN'T PLANNING TO GO THERE ANYWAY" TO WS-E-MSG
                    PERFORM FAIL
                END-IF
            WHEN "RE"
                IF ST-LAB2(WS-J) NOT = 0
                    PERFORM FIND-STMT-BY-LABEL
                ELSE
                    MOVE 'Y' TO WS-FOUND
                END-IF
                IF WS-FOUND = 'N'
                    MOVE 139 TO WS-E-CODE
                    MOVE "I WASN'T PLANNING TO GO THERE ANYWAY" TO WS-E-MSG
                    PERFORM FAIL
                END-IF
            WHEN "CF"
                MOVE 'N' TO WS-FOUND
                PERFORM VARYING WS-I FROM 1 BY 1
                        UNTIL WS-I > WS-NST OR WS-FOUND = 'Y'
                    IF ST-LAB(WS-I) = ST-LAB2(WS-J)
                        MOVE 'Y' TO WS-FOUND
                    END-IF
                END-PERFORM
                IF WS-FOUND = 'N'
                    MOVE 444 TO WS-E-CODE
                    MOVE "IT CAME FROM BEYOND SPACE" TO WS-E-MSG
                    PERFORM FAIL
                END-IF
                COMPUTE WS-I = WS-J + 1
                PERFORM VARYING WS-I FROM WS-I BY 1
                        UNTIL WS-I > WS-NST OR WS-FATAL = 'Y'
                    IF ST-KIND(WS-I) = 'CF'
                       AND ST-LAB2(WS-I) = ST-LAB2(WS-J)
                        MOVE 555 TO WS-E-CODE
                        MOVE "FLOW DIAGRAM IS EXCESSIVELY CONNECTED" TO WS-E-MSG
                        PERFORM FAIL
                    END-IF
                END-PERFORM
        END-EVALUATE
    END-PERFORM.

FIND-STMT-BY-LABEL.
    MOVE 'N' TO WS-FOUND
    PERFORM VARYING WS-I FROM 1 BY 1
            UNTIL WS-I > WS-NST OR WS-FOUND = 'Y'
        IF ST-LAB(WS-I) = ST-LAB2(WS-J)
            MOVE 'Y' TO WS-FOUND
        END-IF
    END-PERFORM.

PARSE-COMMAND.
    IF WS-DUMP NOT = SPACES
        MOVE TK-LINE(WS-P) TO WS-EDNUM
        DISPLAY "CMD start p=" WS-P " kind=" TK-KIND(WS-P)
                " txt=[" FUNCTION TRIM(TK-TXT(WS-P)) "] line="
                FUNCTION TRIM(WS-EDNUM) UPON STDERR
    END-IF
    IF TK-KIND(WS-P) = 'X'
        MOVE 0 TO WS-E-CODE
        MOVE "UNRECOGNISED CHARACTER IN SOURCE" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    ADD 1 TO WS-NST
    IF WS-NST > 4000
        MOVE 87 TO WS-E-CODE
        MOVE "PROGRAM TOO LARGE FOR INTERPRETER" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE 0 TO ST-LAB(WS-NST)
    MOVE 0 TO ST-LAB2(WS-NST)
    MOVE SPACE TO ST-PLEASE(WS-NST)
    MOVE SPACE TO ST-ABST(WS-NST)
    MOVE SPACES TO ST-KIND(WS-NST)
    MOVE SPACE TO ST-LCLS(WS-NST)
    MOVE 0 TO ST-LIDX(WS-NST)
    MOVE 0 TO ST-OS(WS-NST)
    MOVE 0 TO ST-OE(WS-NST)
    MOVE TK-LINE(WS-P) TO ST-LINE(WS-NST)

    IF TK-KIND(WS-P) = 'L'
        IF TK-NUM(WS-P) = 0
            MOVE 197 TO WS-E-CODE
            MOVE "SO!  65535 LABELS AREN'T ENOUGH FOR YOU?" TO WS-E-MSG
            PERFORM FAIL
            EXIT PARAGRAPH
        END-IF
        MOVE TK-NUM(WS-P) TO ST-LAB(WS-NST)
        ADD 1 TO WS-P
    END-IF
    IF WS-P > WS-NTOK
        MOVE 87 TO WS-E-CODE
        MOVE "STATEMENT ENDS AFTER LABEL" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF

    EVALUATE TK-TXT(WS-P)
        WHEN "PLEASE"
            MOVE 'Y' TO ST-PLEASE(WS-NST)
            PERFORM UNTIL WS-P > WS-NTOK OR TK-TXT(WS-P) NOT = "PLEASE"
                ADD 1 TO WS-POLIT
                ADD 1 TO WS-P
            END-PERFORM
            IF WS-P <= WS-NTOK AND TK-TXT(WS-P) = "DO"
                ADD 1 TO WS-P
            END-IF
        WHEN "DO"
            ADD 1 TO WS-P
        WHEN "MAYBE"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: MAYBE" TO WS-E-MSG
            PERFORM FAIL
            EXIT PARAGRAPH
        WHEN OTHER
            *> The reference compiles non-statement text into a splattered
            *> no-op: it never forms a statement, so it never executes.
            MOVE 'UN' TO ST-KIND(WS-NST)
            PERFORM SKIP-TO-NEXT-STATEMENT
            EXIT PARAGRAPH
    END-EVALUATE

    IF WS-P <= WS-NTOK AND TK-TXT(WS-P) = "NOT"
        MOVE 'Y' TO ST-ABST(WS-NST)
        ADD 1 TO WS-P
    END-IF
    IF WS-P > WS-NTOK
        MOVE 87 TO WS-E-CODE
        MOVE "STATEMENT ENDS AFTER PREAMBLE" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF

    IF TK-KIND(WS-P) = 'L'
        IF WS-P < WS-NTOK AND TK-TXT(WS-P + 1) = "NEXT"
            PERFORM PARSE-NEXT
            EXIT PARAGRAPH
        END-IF
        *> any other statement may carry a label here too
        IF ST-LAB(WS-NST) = 0
            MOVE TK-NUM(WS-P) TO ST-LAB(WS-NST)
        END-IF
        ADD 1 TO WS-P
        IF WS-P > WS-NTOK
            EXIT PARAGRAPH
        END-IF
    END-IF
    EVALUATE TK-TXT(WS-P)
        WHEN "READ"
            PERFORM PARSE-READ-OUT
        WHEN "WRITE"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: WRITE IN" TO WS-E-MSG
            PERFORM FAIL
        WHEN "GIVE"
            PERFORM PARSE-GIVE-UP
        WHEN "NEXT"
            PERFORM PARSE-NEXT
        WHEN "RESUME"
            PERFORM PARSE-RESUME
        WHEN "ABSTAIN"
            PERFORM PARSE-ABSTAIN
        WHEN "REINSTATE"
            PERFORM PARSE-REINSTATE
        WHEN "COME"
            PERFORM PARSE-COME-FROM
        WHEN "FORGET"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: FORGET" TO WS-E-MSG
            PERFORM FAIL
        WHEN "STASH"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: STASH" TO WS-E-MSG
            PERFORM FAIL
        WHEN "RETRIEVE"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: RETRIEVE" TO WS-E-MSG
            PERFORM FAIL
        WHEN "IGNORE"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: IGNORE" TO WS-E-MSG
            PERFORM FAIL
        WHEN "REMEMBER"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: REMEMBER" TO WS-E-MSG
            PERFORM FAIL
        WHEN "ONCE"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: ONCE" TO WS-E-MSG
            PERFORM FAIL
        WHEN "AGAIN"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: AGAIN" TO WS-E-MSG
            PERFORM FAIL
        WHEN "PIN"
            MOVE 88 TO WS-E-CODE
            MOVE "UNSUPPORTED CONSTRUCT: PIN" TO WS-E-MSG
            PERFORM FAIL
        WHEN OTHER
            PERFORM PARSE-ASSIGN
    END-EVALUATE.

*> advance past the current statement-ish run of tokens: stop at a label or a
*> preamble token, which is where the next command begins
SKIP-TO-NEXT-STATEMENT.
    PERFORM UNTIL WS-P > WS-NTOK
        IF TK-KIND(WS-P) = 'L'
            EXIT PERFORM
        END-IF
        IF TK-TXT(WS-P) = "DO" OR TK-TXT(WS-P) = "PLEASE"
           OR TK-TXT(WS-P) = "MAYBE"
            EXIT PERFORM
        END-IF
        ADD 1 TO WS-P
    END-PERFORM.

PARSE-TARGET-LABEL.
    IF WS-P > WS-NTOK OR TK-KIND(WS-P) NOT = 'L'
        MOVE 87 TO WS-E-CODE
        MOVE "EXPECTED STATEMENT LABEL IN PARENTHESES" TO WS-E-MSG
        PERFORM FAIL
        MOVE 0 TO WS-LBL
        EXIT PARAGRAPH
    END-IF
    MOVE TK-NUM(WS-P) TO WS-LBL
    ADD 1 TO WS-P.

PARSE-GIVE-UP.
    MOVE 'GU' TO ST-KIND(WS-NST)
    ADD 1 TO WS-P
    IF WS-P <= WS-NTOK AND TK-TXT(WS-P) = "UP"
        ADD 1 TO WS-P
    ELSE
        MOVE 87 TO WS-E-CODE
        MOVE "GIVE REQUIRES UP" TO WS-E-MSG
        PERFORM FAIL
    END-IF.

*> form: DO (100) NEXT -- label first, then the NEXT keyword
PARSE-NEXT.
    MOVE 'NX' TO ST-KIND(WS-NST)
    PERFORM PARSE-TARGET-LABEL
    IF WS-FATAL = 'Y'
        EXIT PARAGRAPH
    END-IF
    IF WS-P <= WS-NTOK AND TK-TXT(WS-P) = "NEXT"
        ADD 1 TO WS-P
    ELSE
        MOVE 87 TO WS-E-CODE
        MOVE "NEXT STATEMENT REQUIRES THE NEXT KEYWORD" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE WS-LBL TO ST-LAB2(WS-NST).

PARSE-RESUME.
    MOVE 'RS' TO ST-KIND(WS-NST)
    ADD 1 TO WS-P
    MOVE WS-NOP TO ST-OS(WS-NST)
    ADD 1 TO ST-OS(WS-NST)
    PERFORM PARSE-EXPR
    MOVE WS-NOP TO ST-OE(WS-NST).

PARSE-ABSTAIN.
    MOVE 'AB' TO ST-KIND(WS-NST)
    ADD 1 TO WS-P
    IF WS-P <= WS-NTOK AND TK-TXT(WS-P) = "FROM"
        ADD 1 TO WS-P
    ELSE
        MOVE 87 TO WS-E-CODE
        MOVE "ABSTAIN REQUIRES FROM" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    PERFORM PARSE-TARGET-LABEL
    MOVE WS-LBL TO ST-LAB2(WS-NST).

PARSE-REINSTATE.
    MOVE 'RE' TO ST-KIND(WS-NST)
    ADD 1 TO WS-P
    PERFORM PARSE-TARGET-LABEL
    MOVE WS-LBL TO ST-LAB2(WS-NST).

PARSE-COME-FROM.
    MOVE 'CF' TO ST-KIND(WS-NST)
    ADD 1 TO WS-P
    IF WS-P <= WS-NTOK AND TK-TXT(WS-P) = "FROM"
        ADD 1 TO WS-P
    ELSE
        MOVE 87 TO WS-E-CODE
        MOVE "COME REQUIRES FROM" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    PERFORM PARSE-TARGET-LABEL
    MOVE WS-LBL TO ST-LAB2(WS-NST).

PARSE-READ-OUT.
    MOVE 'RO' TO ST-KIND(WS-NST)
    ADD 1 TO WS-P
    IF WS-P <= WS-NTOK AND TK-TXT(WS-P) = "OUT"
        ADD 1 TO WS-P
    ELSE
        MOVE 87 TO WS-E-CODE
        MOVE "READ REQUIRES OUT" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE WS-NOP TO ST-OS(WS-NST)
    ADD 1 TO ST-OS(WS-NST)
    PERFORM UNTIL WS-FATAL = 'Y'
        PERFORM EMIT-MARK
        PERFORM PARSE-UNAMBIG
        IF WS-FATAL = 'Y'
            EXIT PERFORM
        END-IF
        IF WS-P <= WS-NTOK AND TK-KIND(WS-P) = 'P'
            ADD 1 TO WS-P
        ELSE
            EXIT PERFORM
        END-IF
    END-PERFORM
    MOVE WS-NOP TO ST-OE(WS-NST).

PARSE-ASSIGN.
    IF TK-KIND(WS-P) NOT = 'V'
        MOVE 0 TO WS-E-CODE
        MOVE "UNRECOGNISED STATEMENT" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    IF TK-CLS(WS-P) = ',' OR TK-CLS(WS-P) = ';'
        MOVE 88 TO WS-E-CODE
        MOVE "UNSUPPORTED CONSTRUCT: ARRAY" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE 'AS' TO ST-KIND(WS-NST)
    MOVE TK-CLS(WS-P) TO ST-LCLS(WS-NST)
    *> check the untruncated token value: ST-LIDX is 2 bytes, so a value such as
    *> .65537 would otherwise alias variable 1
    PERFORM CHECK-VAR-NUM
    IF WS-FATAL = 'Y'
        EXIT PARAGRAPH
    END-IF
    MOVE TK-NUM(WS-P) TO ST-LIDX(WS-NST)
    ADD 1 TO WS-P
    IF WS-P > WS-NTOK OR TK-TXT(WS-P) NOT = "<-"
        MOVE 0 TO WS-E-CODE
        MOVE "UNRECOGNISED STATEMENT" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    ADD 1 TO WS-P
    MOVE WS-NOP TO ST-OS(WS-NST)
    ADD 1 TO ST-OS(WS-NST)
    PERFORM PARSE-EXPR
    MOVE WS-NOP TO ST-OE(WS-NST).

*> ------------------------------------------------------------ expressions
*> expr := unambig { ('$'|'~') unambig }  -- right associative, per parser.y.
*> Operators are collected per nesting level and emitted in reverse, because a
*> nested group re-enters this paragraph and must not clobber the outer chain.
PARSE-EXPR.
    ADD 1 TO WS-ELV
    IF WS-ELV > 64
        MOVE 88 TO WS-E-CODE
        MOVE "EXPRESSION NESTING TOO DEEP" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE 0 TO WS-EX-NOPS(WS-ELV)
    PERFORM PARSE-UNAMBIG
    IF WS-FATAL = 'Y'
        SUBTRACT 1 FROM WS-ELV
        EXIT PARAGRAPH
    END-IF
    PERFORM UNTIL WS-FATAL = 'Y'
        IF WS-P > WS-NTOK
            EXIT PERFORM
        END-IF
        IF TK-KIND(WS-P) NOT = 'O'
            EXIT PERFORM
        END-IF
        IF TK-TXT(WS-P)(1:1) NOT = '$' AND TK-TXT(WS-P)(1:1) NOT = '~'
            EXIT PERFORM
        END-IF
        IF WS-EX-NOPS(WS-ELV) >= 64
            MOVE 88 TO WS-E-CODE
            MOVE "EXPRESSION CHAIN TOO LONG" TO WS-E-MSG
            PERFORM FAIL
            EXIT PERFORM
        END-IF
        ADD 1 TO WS-EX-NOPS(WS-ELV)
        MOVE TK-TXT(WS-P)(1:1) TO WS-EX-OPS(WS-ELV, WS-EX-NOPS(WS-ELV))
        ADD 1 TO WS-P
        PERFORM PARSE-UNAMBIG
    END-PERFORM
    IF WS-FATAL = 'N'
        PERFORM VARYING WS-K2 FROM WS-EX-NOPS(WS-ELV) BY -1
                UNTIL WS-K2 < 1
            MOVE WS-EX-OPS(WS-ELV, WS-K2) TO WS-OPCH
            PERFORM EMIT-BIN
        END-PERFORM
    END-IF
    SUBTRACT 1 FROM WS-ELV.

PARSE-UNAMBIG.
    IF WS-P > WS-NTOK
        MOVE 87 TO WS-E-CODE
        MOVE "EXPRESSION ENDS EARLY" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    EVALUATE TK-KIND(WS-P)
        WHEN 'N'
            IF TK-NUM(WS-P) > 65535 OR WS-CONST-OVF = 'Y'
                MOVE 17 TO WS-E-CODE
                MOVE "CONSTANT OUT OF RANGE" TO WS-E-MSG
                PERFORM FAIL
                EXIT PARAGRAPH
            END-IF
            PERFORM EMIT-CONST
            MOVE 1 TO WS-W
            ADD 1 TO WS-P
        WHEN 'V'
            PERFORM PARSE-VAR
        WHEN 'C'
            PERFORM PARSE-PREFIX-UNAMBIG
        WHEN 'G'
            PERFORM PARSE-GROUP
        WHEN 'O'
            MOVE 87 TO WS-E-CODE
            MOVE "UNARY OPERATOR NEEDS A TYPE PREFIX OR A GROUP" TO WS-E-MSG
            PERFORM FAIL
        WHEN OTHER
            MOVE 0 TO WS-E-CODE
                   MOVE "UNRECOGNISED STATEMENT" TO WS-E-MSG
            PERFORM FAIL
    END-EVALUATE.

PARSE-VAR.
    IF TK-CLS(WS-P) = ',' OR TK-CLS(WS-P) = ';'
        MOVE 88 TO WS-E-CODE
        MOVE "UNSUPPORTED CONSTRUCT: ARRAY REFERENCE" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    PERFORM CHECK-VAR-NUM
    IF WS-FATAL = 'Y'
        EXIT PARAGRAPH
    END-IF
    ADD 1 TO WS-NOP
    IF TK-CLS(WS-P) = '.'
        MOVE 'S ' TO OP-K(WS-NOP)
        MOVE 1 TO WS-W
    ELSE
        MOVE 'T ' TO OP-K(WS-NOP)
        MOVE 2 TO WS-W
    END-IF
    MOVE TK-NUM(WS-P) TO OP-V(WS-NOP)
    MOVE WS-W TO OP-W(WS-NOP)
    ADD 1 TO WS-P.

PARSE-PREFIX-UNAMBIG.
    MOVE TK-CLS(WS-P) TO WS-CLSC
    ADD 1 TO WS-P
    IF WS-P > WS-NTOK OR TK-KIND(WS-P) NOT = 'O'
        MOVE 87 TO WS-E-CODE
        MOVE "EXPECTED A UNARY OPERATOR AFTER A TYPE PREFIX" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE TK-TXT(WS-P)(1:1) TO WS-OPCH
    MOVE WS-OPCH TO WS-UOPCH
    PERFORM CHECK-UNARY-OP
    IF WS-FATAL = 'Y'
        EXIT PARAGRAPH
    END-IF
    ADD 1 TO WS-P
    IF WS-P > WS-NTOK OR TK-KIND(WS-P) NOT = 'N'
        MOVE 87 TO WS-E-CODE
        MOVE "EXPECTED A NUMBER AFTER A UNARY OPERATOR" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    IF WS-CLSC = '#' AND TK-NUM(WS-P) > 65535
        MOVE 17 TO WS-E-CODE
        MOVE "CONSTANT OUT OF RANGE" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    IF WS-CLSC = '#'
        PERFORM EMIT-CONST
    ELSE
        PERFORM CHECK-VAR-NUM
        IF WS-FATAL = 'Y'
            EXIT PARAGRAPH
        END-IF
        ADD 1 TO WS-NOP
        IF WS-CLSC = '.'
            MOVE 'S ' TO OP-K(WS-NOP)
            MOVE 1 TO WS-W
        ELSE
            MOVE 'T ' TO OP-K(WS-NOP)
            MOVE 2 TO WS-W
        END-IF
        MOVE TK-NUM(WS-P) TO OP-V(WS-NOP)
        MOVE WS-W TO OP-W(WS-NOP)
    END-IF
    ADD 1 TO WS-P
    PERFORM EMIT-UNARY.

PARSE-GROUP.
    IF TK-KIND(WS-P) NOT = 'G'
        MOVE 87 TO WS-E-CODE
        MOVE "EXPECTED A GROUP" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    ADD 1 TO WS-GDEPTH
    IF WS-GDEPTH > 32
        MOVE 88 TO WS-E-CODE
        MOVE "GROUP NESTING TOO DEEP" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE TK-TXT(WS-P)(1:1) TO WS-GSTK(WS-GDEPTH:1)
    ADD 1 TO WS-P
    IF WS-P <= WS-NTOK AND TK-KIND(WS-P) = 'O'
        MOVE TK-TXT(WS-P)(1:1) TO WS-OPCH
        MOVE WS-OPCH TO WS-UOPCH
        PERFORM CHECK-UNARY-OP
        IF WS-FATAL = 'Y'
            EXIT PARAGRAPH
        END-IF
        ADD 1 TO WS-P
        PERFORM PARSE-EXPR
        IF WS-FATAL = 'Y'
            EXIT PARAGRAPH
        END-IF
        PERFORM EMIT-UNARY
    ELSE
        PERFORM PARSE-EXPR
        IF WS-FATAL = 'Y'
            EXIT PARAGRAPH
        END-IF
    END-IF
    IF WS-P <= WS-NTOK AND TK-KIND(WS-P) = 'G'
       AND TK-TXT(WS-P)(1:1) = WS-GSTK(WS-GDEPTH:1)
        SUBTRACT 1 FROM WS-GDEPTH
        ADD 1 TO WS-P
    ELSE
        MOVE 0 TO WS-E-CODE
        MOVE "UNRECOGNISED STATEMENT" TO WS-E-MSG
        PERFORM FAIL
    END-IF.

CHECK-VAR-NUM.
    IF WS-CONST-OVF = 'Y' OR TK-NUM(WS-P) > 65535
        MOVE 200 TO WS-E-CODE
        MOVE "NOTHING VENTURED, NOTHING GAINED" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    IF TK-NUM(WS-P) < 1
        MOVE 200 TO WS-E-CODE
        MOVE "NOTHING VENTURED, NOTHING GAINED" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    IF TK-NUM(WS-P) > WS-VARLIM
        MOVE 88 TO WS-E-CODE
        MOVE "UNSUPPORTED: VARIABLE NUMBER ABOVE INTERPRETER TABLE" TO WS-E-MSG
        PERFORM FAIL
    END-IF.

CHECK-UNARY-OP.
    IF WS-OPCH = '&' OR WS-OPCH = 'V' OR WS-OPCH = '?'
        CONTINUE
    ELSE
        MOVE 88 TO WS-E-CODE
        MOVE "UNSUPPORTED UNARY OPERATOR (ONLY & V ?)" TO WS-E-MSG
        PERFORM FAIL
    END-IF.

EMIT-CONST.
    ADD 1 TO WS-NOP
    MOVE 'C ' TO OP-K(WS-NOP)
    COMPUTE OP-V(WS-NOP) = TK-NUM(WS-P)
    MOVE 1 TO OP-W(WS-NOP).

EMIT-MARK.
    ADD 1 TO WS-NOP
    MOVE 'Xx' TO OP-K(WS-NOP)
    MOVE 0 TO OP-V(WS-NOP)
    MOVE 1 TO OP-W(WS-NOP).

EMIT-UNARY.
    ADD 1 TO WS-NOP
    MOVE 'U ' TO OP-K(WS-NOP)
    MOVE FUNCTION ORD(WS-UOPCH) TO OP-V(WS-NOP)
    MOVE 0 TO OP-W(WS-NOP).

EMIT-BIN.
    ADD 1 TO WS-NOP
    MOVE 'B ' TO OP-K(WS-NOP)
    MOVE FUNCTION ORD(WS-OPCH) TO OP-V(WS-NOP)
    MOVE 0 TO OP-W(WS-NOP).

*> ============================================================ POLITENESS
POLITENESS-CHECK.
    MOVE 0 TO WS-NREAL
    PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-NST
        IF ST-KIND(WS-I) NOT = 'UN'
            ADD 1 TO WS-NREAL
        END-IF
    END-PERFORM
    IF WS-NREAL > 2
        IF WS-POLIT = 0
            MOVE 79 TO WS-E-CODE
            MOVE "INSUFFICIENT PLEASE" TO WS-E-MSG
            PERFORM FAIL
        ELSE
            IF (WS-NREAL - 1) / WS-POLIT >= 5
                MOVE 79 TO WS-E-CODE
                MOVE "INSUFFICIENT PLEASE" TO WS-E-MSG
                PERFORM FAIL
            ELSE
                IF WS-NREAL / WS-POLIT < 3
                    MOVE 99 TO WS-E-CODE
                    MOVE "PROGRAMMER IS OVERLY POLITE" TO WS-E-MSG
                    PERFORM FAIL
                END-IF
            END-IF
        END-IF
    END-IF.

*> ============================================================== EXECUTOR
EXECUTE-PROGRAM.
    MOVE 1 TO WS-PC
    MOVE 0 TO WS-RSP
    PERFORM UNTIL WS-PC > WS-NST OR WS-FATAL = 'Y'
        ADD 1 TO WS-NSTEP
        IF WS-NSTEP > 20000000
            MOVE 63 TO WS-E-CODE
            MOVE "PROGRAM TOOK TOO LONG (STEP LIMIT)" TO WS-E-MSG
            PERFORM FAIL
            EXIT PERFORM
        END-IF
        IF ST-ABST(WS-PC) = 'Y'
            IF ST-LAB(WS-PC) = 0
                ADD 1 TO WS-PC
            ELSE
                *> An abstained statement does not run, but a COME FROM
                *> watching its label still transfers control.
                PERFORM TRY-COME-FROM
                IF WS-FATAL = 'N'
                    IF WS-FOUND = 'Y'
                        PERFORM RUN-STATEMENT
                    ELSE
                        ADD 1 TO WS-PC
                    END-IF
                END-IF
            END-IF
        ELSE
            IF ST-LAB(WS-PC) = 0
                PERFORM RUN-STATEMENT
            ELSE
                MOVE ST-LAB(WS-PC) TO WS-LBL
                PERFORM RUN-STATEMENT
                IF WS-FATAL = 'N' AND WS-NOINC = 'N'
                    PERFORM COME-FROM-TO-LBL
                END-IF
            END-IF
        END-IF
    END-PERFORM
    IF WS-FATAL = 'N' AND WS-GU = 'N'
        MOVE 129 TO WS-E-CODE
        MOVE "PROGRAM HAS GOTTEN LOST" TO WS-E-MSG
        PERFORM FAIL
    END-IF.

COME-FROM-TO-LBL.
    MOVE 'N' TO WS-FOUND
    PERFORM VARYING WS-J FROM 1 BY 1
            UNTIL WS-J > WS-NST OR WS-FOUND = 'Y'
        IF ST-KIND(WS-J) = 'CF' AND ST-LAB2(WS-J) = WS-LBL
           AND ST-ABST(WS-J) NOT = 'Y'
            MOVE 'Y' TO WS-FOUND
            MOVE WS-J TO WS-PC
        END-IF
    END-PERFORM.

TRY-COME-FROM.
    MOVE ST-LAB(WS-PC) TO WS-LBL
    MOVE 'N' TO WS-FOUND
    PERFORM VARYING WS-J FROM 1 BY 1
            UNTIL WS-J > WS-NST OR WS-FOUND = 'Y'
        IF ST-KIND(WS-J) = 'CF' AND ST-LAB2(WS-J) = WS-LBL
           AND ST-ABST(WS-J) NOT = 'Y'
            MOVE 'Y' TO WS-FOUND
            MOVE WS-J TO WS-PC
        END-IF
    END-PERFORM.

RUN-STATEMENT.
    IF WS-DUMP NOT = SPACES
        MOVE ST-LINE(WS-PC) TO WS-EDNUM
        DISPLAY "RUN pc=" WS-PC " kind=[" ST-KIND(WS-PC) "] lab=" ST-LAB(WS-PC)
                " lab2=" ST-LAB2(WS-PC) " line=" FUNCTION TRIM(WS-EDNUM)
                UPON STDERR
    END-IF
    MOVE 'N' TO WS-NOINC
    EVALUATE ST-KIND(WS-PC)
        WHEN "AS"
            PERFORM DO-ASSIGN
        WHEN "RO"
            PERFORM DO-READ-OUT
        WHEN "GU"
            MOVE 'Y' TO WS-GU
            MOVE 'Y' TO WS-NOINC
            COMPUTE WS-PC = WS-NST + 1
        WHEN "NX"
            PERFORM DO-NEXT
            MOVE 'Y' TO WS-NOINC
        WHEN "RS"
            PERFORM DO-RESUME
            MOVE 'Y' TO WS-NOINC
        WHEN "AB"
            PERFORM DO-ABSTAIN
        WHEN "RE"
            PERFORM DO-REINSTATE
        WHEN "CF"
            CONTINUE
        WHEN "UN"
            CONTINUE
        WHEN OTHER
            MOVE 87 TO WS-E-CODE
            MOVE "INTERNAL: UNKNOWN STATEMENT KIND" TO WS-E-MSG
            PERFORM FAIL
    END-EVALUATE
    IF WS-FATAL = 'N' AND WS-NOINC = 'N' AND WS-PC <= WS-NST
        ADD 1 TO WS-PC
    END-IF.

DO-ASSIGN.
    PERFORM EVAL-RANGE
    IF WS-FATAL = 'Y'
        EXIT PARAGRAPH
    END-IF
    IF ST-LCLS(WS-PC) = '.'
        IF WS-RV > 65535
            MOVE 275 TO WS-E-CODE
            MOVE "ONESPOT OVERFLOW" TO WS-E-MSG
            PERFORM FAIL
            EXIT PARAGRAPH
        END-IF
        MOVE WS-RV TO WS-REG-S(ST-LIDX(WS-PC))
    ELSE
        MOVE WS-RV TO WS-REG-T(ST-LIDX(WS-PC))
    END-IF.

DO-READ-OUT.
    MOVE 0 TO WS-SP
    MOVE 0 TO WS-I
    PERFORM VARYING WS-J FROM ST-OS(WS-PC) BY 1
            UNTIL WS-J > ST-OE(WS-PC) OR WS-FATAL = 'Y'
        IF OP-K(WS-J) = 'Xx'
            IF WS-SP > 0
                PERFORM PRINT-TOP
            END-IF
            MOVE 0 TO WS-SP
        ELSE
            PERFORM EXEC-OP
        END-IF
    END-PERFORM
    IF WS-FATAL = 'N' AND WS-SP > 0
        PERFORM PRINT-TOP
    END-IF.

PRINT-TOP.
    IF WS-SP <> 1
        MOVE 87 TO WS-E-CODE
        MOVE "INTERNAL: BAD READ OUT ITEM" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE SK-V(1) TO WS-VAL
    PERFORM ROMAN-OUT.

DO-NEXT.
    IF WS-RSP >= 128
        MOVE 275 TO WS-E-CODE
        MOVE "NEXT STACK OVERFLOW" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    ADD 1 TO WS-RSP
    COMPUTE WS-RSTK(WS-RSP) = WS-PC + 1
    MOVE 'N' TO WS-FOUND
    PERFORM VARYING WS-J FROM 1 BY 1
            UNTIL WS-J > WS-NST OR WS-FOUND = 'Y'
        IF ST-LAB(WS-J) = ST-LAB2(WS-PC)
            MOVE 'Y' TO WS-FOUND
            MOVE WS-J TO WS-PC
        END-IF
    END-PERFORM
    IF WS-FOUND = 'N'
        MOVE 129 TO WS-E-CODE
        MOVE "PROGRAM HAS GOTTEN LOST" TO WS-E-MSG
        PERFORM FAIL
    END-IF.

DO-RESUME.
    PERFORM EVAL-RANGE
    IF WS-FATAL = 'Y'
        EXIT PARAGRAPH
    END-IF
    IF WS-RV = 0
        MOVE 621 TO WS-E-CODE
        MOVE "ERROR TYPE 621 ENCOUNTERED" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    IF WS-RV > WS-RSP
        MOVE 632 TO WS-E-CODE
        MOVE "THE NEXT STACK RUPTURES.  ALL DIE.  OH, THE EMBARRASSMENT!" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    *> ick: ick_nextindex -= amount; jump to that frame's return address.
    COMPUTE WS-J = WS-RSP - WS-RV + 1
    MOVE WS-RSTK(WS-J) TO WS-PC
    COMPUTE WS-RSP = WS-RSP - WS-RV.

DO-ABSTAIN.
    PERFORM FIND-LABEL-STMT
    IF WS-FOUND = 'N'
        MOVE 139 TO WS-E-CODE
        MOVE "I WASN'T PLANNING TO GO THERE ANYWAY" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE 'Y' TO ST-ABST(WS-MATCH).

DO-REINSTATE.
    PERFORM FIND-LABEL-STMT
    IF WS-FOUND = 'N'
        MOVE 139 TO WS-E-CODE
        MOVE "I WASN'T PLANNING TO GO THERE ANYWAY" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE 'N' TO ST-ABST(WS-MATCH).

FIND-LABEL-STMT.
    MOVE 'N' TO WS-FOUND
    MOVE 0 TO WS-MATCH
    PERFORM VARYING WS-J FROM 1 BY 1
            UNTIL WS-J > WS-NST OR WS-FOUND = 'Y'
        IF ST-LAB(WS-J) = ST-LAB2(WS-PC)
            MOVE 'Y' TO WS-FOUND
            MOVE WS-J TO WS-MATCH
        END-IF
    END-PERFORM.

*> -------------------------------------------------------- RPN evaluation
EVAL-RANGE.
    MOVE 0 TO WS-SP
    PERFORM VARYING WS-J FROM ST-OS(WS-PC) BY 1
            UNTIL WS-J > ST-OE(WS-PC) OR WS-FATAL = 'Y'
        PERFORM EXEC-OP
    END-PERFORM
    IF WS-FATAL = 'N'
        IF WS-SP <> 1
            MOVE 87 TO WS-E-CODE
            MOVE "INTERNAL: BAD EXPRESSION STACK" TO WS-E-MSG
            PERFORM FAIL
        ELSE
            MOVE SK-V(1) TO WS-RV
            MOVE SK-W(1) TO WS-RW
        END-IF
    END-IF.

EXEC-OP.
    EVALUATE OP-K(WS-J)
        WHEN "C "
            ADD 1 TO WS-SP
            MOVE OP-V(WS-J) TO SK-V(WS-SP)
            MOVE 1 TO SK-W(WS-SP)
        WHEN "S "
            ADD 1 TO WS-SP
            MOVE WS-REG-S(OP-V(WS-J)) TO SK-V(WS-SP)
            MOVE 1 TO SK-W(WS-SP)
        WHEN "T "
            ADD 1 TO WS-SP
            MOVE WS-REG-T(OP-V(WS-J)) TO SK-V(WS-SP)
            MOVE 2 TO SK-W(WS-SP)
        WHEN "U "
            PERFORM DO-UNARY
        WHEN "B "
            PERFORM DO-BINARY
        WHEN OTHER
            MOVE 87 TO WS-E-CODE
            MOVE "INTERNAL: BAD OPCODE" TO WS-E-MSG
            PERFORM FAIL
    END-EVALUATE.

DO-UNARY.
    IF WS-SP < 1
        MOVE 87 TO WS-E-CODE
        MOVE "INTERNAL: UNARY STACK UNDERFLOW" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE SK-V(WS-SP) TO WS-A
    MOVE SK-W(WS-SP) TO WS-WID1
    MOVE OP-V(WS-J) TO WS-TMP
    PERFORM APPLY-UNARY
    MOVE WS-C TO SK-V(WS-SP)
    MOVE WS-WID1 TO SK-W(WS-SP).

DO-BINARY.
    IF WS-SP < 2
        MOVE 87 TO WS-E-CODE
        MOVE "INTERNAL: BINARY STACK UNDERFLOW" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    MOVE SK-V(WS-SP - 1) TO WS-A
    MOVE SK-W(WS-SP - 1) TO WS-WID1
    MOVE SK-V(WS-SP) TO WS-B
    MOVE SK-W(WS-SP) TO WS-WID2
    SUBTRACT 1 FROM WS-SP
    IF OP-V(WS-J) = FUNCTION ORD('$')
        PERFORM APPLY-MINGLE
    ELSE
        PERFORM APPLY-SELECT
    END-IF
    MOVE WS-C TO SK-V(WS-SP)
    MOVE WS-WID3 TO SK-W(WS-SP).

*> unary binary logic: bit i = op(bit i, bit (i+1) mod width)
APPLY-UNARY.
    MOVE 0 TO WS-C
    PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I >= 16 * WS-WID1
        COMPUTE WS-POW2 = 2 ** WS-I
        COMPUTE WS-TMP = WS-A / WS-POW2
        COMPUTE WS-BIT1 = FUNCTION MOD(WS-TMP, 2)
        COMPUTE WS-I2 = FUNCTION MOD(WS-I + 1, 16 * WS-WID1)
        COMPUTE WS-POW2B = 2 ** WS-I2
        COMPUTE WS-TMP = WS-A / WS-POW2B
        COMPUTE WS-BIT2 = FUNCTION MOD(WS-TMP, 2)
        IF OP-V(WS-J) = FUNCTION ORD('&')
            IF WS-BIT1 = 1 AND WS-BIT2 = 1
                COMPUTE WS-C = WS-C + WS-POW2
            END-IF
        ELSE
            IF OP-V(WS-J) = FUNCTION ORD('V')
                IF WS-BIT1 = 1 OR WS-BIT2 = 1
                    COMPUTE WS-C = WS-C + WS-POW2
                END-IF
            ELSE
                IF WS-BIT1 NOT = WS-BIT2
                    COMPUTE WS-C = WS-C + WS-POW2
                END-IF
            END-IF
        END-IF
    END-PERFORM.

APPLY-MINGLE.
    MOVE 0 TO WS-C
    MOVE 2 TO WS-WID3
    IF WS-A > 65535 OR WS-B > 65535
        MOVE 533 TO WS-E-CODE
        MOVE "MINGLE OPERAND TOO LARGE" TO WS-E-MSG
        PERFORM FAIL
        EXIT PARAGRAPH
    END-IF
    PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 15
        COMPUTE WS-POW2 = 2 ** WS-I
        COMPUTE WS-TMP = WS-A / WS-POW2
        COMPUTE WS-BIT1 = FUNCTION MOD(WS-TMP, 2)
        COMPUTE WS-TMP = WS-B / WS-POW2
        COMPUTE WS-BIT2 = FUNCTION MOD(WS-TMP, 2)
        COMPUTE WS-C = WS-C + WS-BIT1 * (2 ** (2 * WS-I + 1))
                          + WS-BIT2 * (2 ** (2 * WS-I))
    END-PERFORM.

*> ick_iselect (src/fiddle.c): while (s) { if (s & i) { t |= r & i; s ^= i; i <<= 1 }
*>  else { s >>= 1; r >>= 1 } } -- reproduces the reference bit-for-bit,
*>  including its behaviour where bits are not fully compacted.
APPLY-SELECT.
    MOVE 0 TO WS-C
    MOVE WS-WID2 TO WS-WID3
    MOVE WS-A TO WS-R
    MOVE WS-B TO WS-S
    MOVE 1 TO WS-POW2
    PERFORM UNTIL WS-S = 0
        COMPUTE WS-TMP = WS-S / WS-POW2
        COMPUTE WS-BIT2 = FUNCTION MOD(WS-TMP, 2)
        IF WS-BIT2 = 1
            COMPUTE WS-TMP = WS-R / WS-POW2
            COMPUTE WS-BIT1 = FUNCTION MOD(WS-TMP, 2)
            IF WS-BIT1 = 1
                COMPUTE WS-C = WS-C + WS-POW2
            END-IF
            SUBTRACT WS-POW2 FROM WS-S
            COMPUTE WS-POW2 = WS-POW2 * 2
        ELSE
            COMPUTE WS-S = FUNCTION INTEGER(WS-S / 2)
            COMPUTE WS-R = FUNCTION INTEGER(WS-R / 2)
        END-IF
    END-PERFORM.

*> ------------------------------------------------------- Roman numerals
ROMAN-OUT.
    MOVE SPACES TO WS-ROMNUM
    MOVE SPACES TO WS-ROMOVB
    MOVE 48 TO WS-RPOS
    IF WS-VAL = 0
        *> ick: butcher() returns "_\n", fprintf("%s\n") adds one more newline
        DISPLAY WS-ZERO-OUT
        EXIT PARAGRAPH
    END-IF
    PERFORM VARYING WS-DPOS FROM 0 BY 1 UNTIL WS-DPOS > 9
        IF WS-VAL = 0
            EXIT PERFORM
        END-IF
        COMPUTE WS-DIGIT = FUNCTION MOD(WS-VAL, 10)
        COMPUTE WS-VAL = FUNCTION INTEGER(WS-VAL / 10)
        PERFORM ROMAN-DIGIT
    END-PERFORM
    COMPUTE WS-ROMLEN = 48 - WS-RPOS
    DISPLAY WS-ROMOVB(WS-RPOS + 1:WS-ROMLEN)
    DISPLAY WS-ROMNUM(WS-RPOS + 1:WS-ROMLEN).

ROMAN-DIGIT.
    COMPUTE WS-CNTT = WS-TB-CNT(WS-DIGIT + 1)
    PERFORM VARYING WS-K FROM WS-CNTT BY -1 UNTIL WS-K < 1
        COMPUTE WS-TMP = WS-TB-COL(WS-DIGIT + 1, WS-K) + 1
        SUBTRACT 1 FROM WS-RPOS
        MOVE WS-GL-ENT(WS-DPOS + 1)(WS-TMP:1) TO WS-ROMNUM(WS-RPOS + 1:1)
        MOVE WS-OV-ENT(WS-DPOS + 1)(WS-TMP:1) TO WS-ROMOVB(WS-RPOS + 1:1)
    END-PERFORM.

*> ------------------------------------------------------------ diagnostics
FAIL.
    IF WS-FATAL = 'N'
        MOVE 'Y' TO WS-FATAL
    END-IF.

REPORT-ERROR.
    MOVE WS-E-CODE TO WS-E-CODE-ED
    DISPLAY "ICL" FUNCTION TRIM(WS-E-CODE-ED) "I	"
            FUNCTION TRIM(WS-E-MSG) UPON STDERR

    DISPLAY "        CORRECT SOURCE AND RESUBNIT" UPON STDERR
    MOVE WS-E-CODE TO RETURN-CODE.
