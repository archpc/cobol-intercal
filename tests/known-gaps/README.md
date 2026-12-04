KNOWN GAP: INTERCAL group delimiters are two characters (0x27 and 0x22) whose
open/close role is decided by C-INTERCAL lexer state (lexer.l:289-298), not by
matching the opening character. Programs that interleave both delimiters inside
one group parse differently here. The COBOL interpreter rejects this program
with ICL000; the reference accepts it and prints two numerals.
Minimal repro: DO :2 <- '#26$'?.5'~#65535'~.5
