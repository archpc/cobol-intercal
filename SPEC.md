# ICINTERP: implemented INTERCAL subset

A COBOL (GnuCOBOL 3.2) interpreter for a subset of C-INTERCAL, written to match
the reference implementation rather than a textbook description of INTERCAL.
Every semantic decision below was taken from the vendored reference sources or
settled by running it; the evidence ledger is `EVIDENCE.md`.

Oracle: `ref/oracle-src/ick` (C-INTERCAL 0.29-era, commit `8a65e8ba`).
Provenance: `ref/PROVENANCE.md`.

## Types

| INTERCAL | Meaning | Support |
|---|---|---|
| `.N` | 16-bit "spot" scalar | yes, N = 1..4096 |
| `:N` | 32-bit "twospot" scalar | yes, N = 1..4096 |
| `,N` | 16-bit array "tail" | rejected: ICL088 (unsupported) |
| `;N` | 32-bit array "hybrid" | rejected: ICL088 |
| `#n` | 16-bit constant | yes, compile error ICL017 above 65535 |

Widths are tracked at run time: an expression value carries its width (16 or 32
bits), and stores into `.N` raise ICL275 ("DON'T BYTE OFF MORE THAN YOU CAN
CHEW") when the value exceeds 65535, matching the reference.

## Operators

| Operator | Arity | Semantics implemented |
|---|---|---|
| `$` | binary | mingle/interleave: bit *i* of the left operand goes to bit 2*i*+1, bit *i* of the right operand to bit 2*i*; 32-bit result; each operand must be <= 0xFFFF else ICL533 (`fiddle.c:ick_mingle`) |
| `~` | binary | select, reproducing `fiddle.c:ick_iselect` exactly, including its shift/clear loop that is not a pure bit compaction; result width follows the right operand |
| `&` | unary | result bit *i* = AND of bits *i* and *i*+1 (bit 15 pairs with bit 0) (`fiddle.c:ick_and16/32`) |
| `V` | unary | same pairing, OR |
| `?` | unary | same pairing, XOR |

Binary operators are right-associative and have no precedence between them
(`parser.y`: `expr : unambig SELECT expr | unambig MINGLE expr`).

Unary operators are written in the prefix positions the grammar accepts:

    #&26        unary AND of a constant
    .&5         unary AND of a spot
    '&.1'       unary AND of a grouped expression
    "V:1"       unary OR of a twospot

The prefix `?`, `&`, `V` forms may be applied to `#`, `.`, `:` type prefixes;
a bare unary operator before an operand is a syntax error, as in the reference.

## Statements

| Statement | Status |
|---|---|
| `.N <- expr`, `:N <- expr` | yes |
| `READ OUT item + item ...` (scalars, twospots, constants) | yes, C-INTERCAL "butchered Roman" rendering (`cesspool.c:butcher`) |
| `GIVE UP` | yes; running off the end is ICL129, as in the reference |
| `(label) NEXT` / `DO (label) NEXT` | yes; jumps to the labelled statement, pushes a return address |
| `RESUME expr` | yes; empty stack is ICL632 |
| `ABSTAIN FROM (label)` / `REINSTATE (label)` | yes; unknown label is ICL139 |
| `COME FROM (label)` | yes; after the labelled statement executes, control transfers to the COME FROM statement, which then continues. The transfer fires even when the labelled statement is abstained, but not when the COME FROM statement itself is |
| `NOT` (before the statement body) | yes: statement starts abstained |
| Label on any statement | yes |

## Non-statements

Text that does not begin with a preamble is not a syntax error in the
reference: it is compiled into a splattered no-op that never executes. The
interpreter behaves the same way, so a program written entirely in lowercase
compiles, executes nothing, and ends with ICL129 — matching the reference.
Politeness counts only real statements, not splattered text.

## Politeness ("Miss Manners")

For a program with N statements and P PLEASE tokens, N > 2, the reference
rejects with ICL079 when P is 0 or `(N-1)/P >= 5`, and with ICL099 when
`N/P < 3` (`perpet.c:1991`). Reproduced exactly; verified over a 48-point
(N, P) grid.

## Diagnostics

Codes that the subset can produce, with the reference's numbers (the process
exit status is that 3-digit number, truncated by the OS, e.g. 632 -> 120):

| Code | Meaning |
|---|---|
| 000 | unrecognised statement (reference echoes the text, exit 0) |
| 017 | constant out of range |
| 079 | insufficiently polite |
| 099 | overly polite |
| 129 | program has gotten lost (ran off the end, or NEXT to a missing label) |
| 139 | ABSTAIN/REINSTATE to a missing label |
| 182 | duplicate statement label |
| 197 | label number above 65535 |
| 200 | variable number 0, or a name that is not a number |
| 621 | `RESUME 0` |
| 275 | onespot overflow |
| 444 | COME FROM a missing label |
| 533 | mingle operand too large |
| 555 | two COME FROMs watching the same label |
| 632 | NEXT stack ruptures (RESUME with an empty stack) |
| 778 | empty program |
| 063 | **interpreter-specific**: step limit (20M statements) |
| 088 | **interpreter-specific**: unsupported construct or capacity limit |

Message text is close to but not byte-identical with the reference's
`ick_lose` output; differential tests compare stdout bytes and exit status.

## Unsupported constructs (deliberate, reported as ICL088)

Arrays and subscripts (`,N`, `;N`, `SUB`), `RESIZE` / `BY` dimensioning,
`STASH`/`RETRIEVE`/`IGNORE`/`REMEMBER`, `FORGET`, `WRITE IN`, `MAYBE` and
`%` execution chance, `ONCE`/`AGAIN`, `PIN`, `CREATE`, `WHILE`, `NEXT FROM`,
computed `COME FROM`, and `GIVE UP` variants.

## Interpreter capacities (reported as ICL088), not language limits

4000 statements, 40000 tokens, 60000 emitted operators, 4096 variables,
64 operators per expression level, 24 nesting levels, 32 group levels,
4096-byte source lines. Exceeding any of these is reported, never silently
truncated.

## Known gaps (evidence in `tests/known-gaps/`)

1. **Group delimiters.** A group token always opens at expression position; a
   group closes only when its delimiter matches the innermost open group
   (`lexer.l:289-298`, `parser.y:656-661`). This reproduces `'#4'`, `''#4''`,
   `"#4"`, `'"#4"'` and nested mixes, but an unbalanced delimiter stream is
   rejected where ick can still accept it. Evidence:
   `tests/known-gaps/001_mixed_quote_group.i`.
2. **Diagnostic text** is not byte-identical (see above). A statement labelled
   `(0)` is ICL197 as in the reference; `ABSTAIN FROM (0)` is accepted silently.
3. **Pathological control flow.** A label with leading zeros (`(0100)`) and
   `COME FROM` watching its own statement diverge: the reference loops until it
   reports ICL123 or is killed, while this interpreter stops at a stack or step
   limit. Both are error paths in the reference.
3. **No input.** `WRITE IN` is unsupported, so no program in the suite reads
   stdin.
4. **No random-error emulation.** C-INTERCAL compiles a deliberate random
   ICL774 failure into every program (`perpet.c:1284`, disabled with `-b`).
   The interpreter never raises it; the harness runs the oracle with `-b` so
   comparisons are deterministic.

## Build and run

    cobc -free -x -o ic ic.cob          # GnuCOBOL 3.2
    ./ic demo/arith.i                    # execute INTERCAL source

Oracle, from the vendored tree (no installer, no network):

    sh ref/build-ick.sh
    ref/oracle-src/ick prog.i && ./prog

Test tools:

    python3 tools/difftest.py tests/cases      # curated differential suite
    python3 tools/politeness_matrix.py         # N/P politeness grid
    python3 tools/fuzz.py --n 40 --seed 7      # randomised differential fuzzing
