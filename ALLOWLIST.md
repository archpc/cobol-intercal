# Source allowlist

This release contains only the files below. Nothing else from the source tree is
included.

## Included

    README.md
    SPEC.md
    .gitignore
    ic.cob
    icinterp.cob
    demo/arith.i
    demo.icn
    t_ops.icn
    tests/run-cases.sh
    tests/tb/build.sh
    tests/tb/intercal_differential.sh
    tests/cases/*.i
    tests/cases/*.expected
    tests/cases/*.i.stderr-contains
    tests/known-gaps/README.md
    tests/known-gaps/001_mixed_quote_group.i

## Excluded

    ref/oracle-src/   vendored C-INTERCAL source and built binaries
    ref/lib/          prebuilt runtime library
    ref/PROVENANCE.md, ref/build-ick.sh, ref/gen-config.py
    REPORT.md, EVIDENCE.md   internal development notes and absolute paths
    .testbench.toml           internal TestBench manifest
    spec/                     probe generators, compiled probes and dumps
    work/                     review notes and scratch output
    ic, icinterp              build products
    tmp/                      scratch output

The third-party oracle is not redistributed. `tests/tb/intercal_differential.sh`
still accepts `ICK=` so a differential run is possible against an external
C-INTERCAL build.

## Verification

    cobc -free -x -o ic ic.cob
    ./ic demo/arith.i
    sh tests/run-cases.sh
    ICK=<path-to-ick> IC=<path-to-ic> sh tests/tb/intercal_differential.sh

Results: demo printed four numerals; golden suite 42 passed, 0 failed, 8 skipped
(the skipped cases have no stored golden output and depend on the reference
compiler); differential suite 50 passed, 0 failed against C-INTERCAL
`8a65e8ba` built with `-b`.

## License

No license file exists in the source project and none was added. The excluded
C-INTERCAL tree carries its own GPL `COPYING`; no part of it is included here.
