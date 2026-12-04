#!/bin/sh
# Golden-file regression suite for ic.cob. No reference compiler required:
# every case carries either .expected (exact stdout) or .stderr-contains
# (a required diagnostic substring for a compile-time error).
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
COBC=${COBC:-cobc}
TMP=${TMPDIR:-/tmp}
BIN="$TMP/ic_cases.$$"
OUT="$TMP/ic_cases.$$.out"
ERR="$TMP/ic_cases.$$.err"
trap 'rm -f "$BIN" "$OUT" "$ERR"' EXIT

if ! command -v "$COBC" >/dev/null 2>&1; then
  echo "error: $COBC not found; set COBC" >&2
  exit 2
fi

"$COBC" -free -x -o "$BIN" "$ROOT/ic.cob"

pass=0
fail=0
skip=0
for src in "$ROOT"/tests/cases/*.i; do
  [ -e "$src" ] || continue
  name=$(basename "$src" .i)
  if "$BIN" "$src" >"$OUT" 2>"$ERR"; then rc=0; else rc=$?; fi
  ok=1
  base=${src%.i}
  if [ -f "$base.expected" ]; then
    cmp -s "$base.expected" "$OUT" || ok=0
  elif [ -f "$src.stderr-contains" ]; then
    grep -Fq "$(cat "$src.stderr-contains")" "$ERR" || ok=0
  else
    echo "TB-SKIP $name  (oracle-dependent; no .expected or .stderr-contains)"
    skip=$((skip + 1))
    continue
  fi
  if [ "$ok" -eq 1 ]; then
    echo "TB-PASS $name"
    pass=$((pass + 1))
  else
    echo "TB-FAIL $name  exit=$rc"
    fail=$((fail + 1))
  fi
done

echo "cases: $pass passed, $fail failed, $skip skipped"
[ "$fail" -eq 0 ]
