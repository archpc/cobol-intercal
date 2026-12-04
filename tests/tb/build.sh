#!/usr/bin/env bash
# Build the COBOL interpreter under TestBench and smoke-test it.
#
# The binary is written to TMPDIR, not the repository: TestBench runs suites in a
# seatbelt sandbox that denies repo writes, and a test suite should not need to
# modify the tree it is testing.
set -u

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT" || { echo "TB-FAIL build  cannot cd to $ROOT"; exit 1; }

if ! command -v cobc >/dev/null 2>&1; then
  echo "TB-FAIL build  cobc (GnuCOBOL) not on PATH"
  exit 1
fi
echo "cobc: $(cobc --version | head -1)"

bin="${TMPDIR:-/tmp}/ic_build.$$"
log="${TMPDIR:-/tmp}/ic_build.$$.log"
if ! cobc -free -x -o "$bin" ic.cob >"$log" 2>&1; then
  echo "TB-FAIL build  cobc failed"
  sed 's/^/    /' "$log"
  exit 1
fi
echo "TB-PASS build (ic.cob compiled to $bin)"

out=$("$bin" demo/arith.i 2>&1)
rc=$?
lines=$(printf '%s\n' "$out" | wc -l | tr -d ' ')
if [ "$rc" -ne 0 ]; then
  echo "TB-FAIL smoke  demo/arith.i exited $rc"
  printf '%s\n' "$out" | sed 's/^/    /'
  exit 1
fi
if [ "$lines" -ne 8 ]; then
  echo "TB-FAIL smoke  expected 8 lines (4 numerals), got $lines:"
  printf '%s\n' "$out" | sed 's/^/    /'
  exit 1
fi
echo "TB-PASS smoke (demo/arith.i: 4 numerals, exit 0)"
