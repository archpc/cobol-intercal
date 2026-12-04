# cobol-intercal

A COBOL (GnuCOBOL 3.2) interpreter for a subset of C-INTERCAL. It implements the
core arithmetic, I/O and control-flow statements and reproduces the reference
implementation's observable behaviour: 16-bit spots and 32-bit twospots, mingle
`$`, select `~`, unary `& V ?`, `READ OUT` with butchered Roman numerals, and
`NEXT` / `RESUME` / `ABSTAIN` / `REINSTATE` / `COME FROM` with the politeness
rule.

`SPEC.md` is the normative description of the implemented subset, the exact
semantics (taken from the C-INTERCAL sources, not from the manual), the
diagnostic exit codes, and the known gaps.

## Build

    cobc -free -x -o ic ic.cob

Requires GnuCOBOL 3.2 or newer. `icinterp.cob` is an earlier, smaller
interpreter for the same subset; `ic.cob` is the full implementation.

## Run

    ./ic demo/arith.i

The demo prints four Roman numerals, one per line:

    VII
    II
    V
    VII

## Test

    sh tests/run-cases.sh

This compiles `ic.cob` into `$TMPDIR`, runs every `tests/cases/*.i`, and
compares exact stdout bytes (`.expected`) or a required diagnostic substring
(`.i.stderr-contains`). It reports 42 passed, 0 failed, 8 skipped. The skipped
cases are semantics probes that have no stored golden output because their
expected result was taken from the reference compiler.

`tests/tb/intercal_differential.sh` is the differential harness used during
development. It needs an executable `ick` (C-INTERCAL); point `ICK=` at one and
`IC=` at the built interpreter. The third-party oracle tree is not included in
this repository. With the oracle available the full curated suite is 50/50.

## Limits

Deliberately unsupported and reported as `ICL088I`: arrays and `SUB`,
`STASH`/`RETRIEVE`, `FORGET`, `WRITE IN`, `MAYBE`/`%`, `ONCE`/`AGAIN`, `PIN`,
`CREATE`, `WHILE`, `NEXT FROM`, computed `COME FROM`. Diagnostic text is close
to, but not byte-identical with, C-INTERCAL's. Capacity limits and the
20-million-statement step limit are documented in `SPEC.md`.
