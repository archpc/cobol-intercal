#!/usr/bin/env bash
# Differential INTERCAL suite for Hermes TestBench.
#
# Compiles each declared INTERCAL case with the reference compiler (configurable,
# never assumed to be on PATH), runs the compiled program and the COBOL
# interpreter, and compares stdout bytes plus exit status. Compile failures are
# reported separately from runtime failures, and both are separated from output
# mismatches. Golden files (<case>.expected) are compared byte-for-byte; negative
# cases declare their expected diagnostic in <case>.stderr-contains.
#
# Markers: TB-PASS <name> / TB-FAIL <name> ... (parsed by the shell_test adapter).
set -u

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
ICK=${ICK:-"$ROOT/ref/oracle-src/ick"}
IC=${IC:-"$ROOT/ic"}
CASES=${CASES:-"$ROOT/tests/cases"}

if [ ! -x "$ICK" ]; then
  echo "TB-FAIL suite oracle-missing  no executable ick at $ICK (set ICK=...)"
  exit 1
fi
# The interpreter defaults to ./ic, but a sandboxed run must not depend on a
# prebuilt binary in the repo (TestBench denies repo writes): build one into
# TMPDIR instead.
if [ ! -x "$IC" ]; then
  IC="${TMPDIR:-/tmp}/ic_dut.$$"
  if ! cobc -free -x -o "$IC" "$ROOT/ic.cob" >"${TMPDIR:-/tmp}/ic_dut.$$.log" 2>&1; then
    echo "TB-FAIL suite interpreter-build  cobc could not build ic.cob"
    sed 's/^/    /' "${TMPDIR:-/tmp}/ic_dut.$$.log"
    exit 1
  fi
  echo "interpreter: $IC (built in TMPDIR)"
else
  echo "interpreter: $IC"
fi

echo "oracle:      $ICK"
echo "oracle sha:  $(shasum -a 256 "$ICK" | cut -d' ' -f1)"
echo "cases:       $CASES"

pass=0
fail=0
fail_names=()

report_fail() {
  local name=$1; shift
  echo "TB-FAIL $name  $*"
  fail=$((fail + 1))
  fail_names+=("$name")
}

# Preserve the raw evidence of a failing case inside TestBench's captured
# suite output: stdout as od -c (byte-exact, including trailing newlines),
# stderr verbatim, and both exit statuses.
dump_case() {
  local work=$1 ref_rc=$2 ic_rc=$3
  echo "    reference exit: $ref_rc   interpreter exit: $ic_rc"
  for stream in ref.out ic.out; do
    [ -f "$work/$stream" ] || continue
    echo "    --- $stream ($(wc -c <"$work/$stream" | tr -d ' ') bytes) ---"
    od -c "$work/$stream" | sed 's/^/    /'
  done
  for stream in ref.err ic.err; do
    [ -s "$work/$stream" ] || continue
    echo "    --- $stream ---"
    sed 's/^/    /' "$work/$stream"
  done
}

for src in "$CASES"/*.i; do
  [ -e "$src" ] || continue
  name=$(basename "$src" .i)
  work=$(mktemp -d "${TMPDIR:-/tmp}/tb_intercal.XXXXXX")

  # --- stage 1: compile with the reference -------------------------------
  cp "$src" "$work/p.i"
  ( cd "$work" && "$ICK" -b p.i ) >"$work/compile.out" 2>"$work/compile.err"
  compile_rc=$?

  # ICL000 is reported as an error but exits 0 and produces no executable.
  if [ "$compile_rc" -eq 0 ] && [ ! -x "$work/p" ]; then
    compile_rc=0
    no_output=1
  else
    no_output=0
  fi

  if [ "$compile_rc" -ne 0 ] || [ "$no_output" -eq 1 ]; then
    # Negative case: the interpreter must reject it with the same status.
    "$IC" "$src" >"$work/ic.out" 2>"$work/ic.err"
    ic_rc=$?
    if [ "$ic_rc" -ne "$compile_rc" ]; then
      report_fail "$name" "compile  reference exit $compile_rc, interpreter exit $ic_rc"
      dump_case "$work" "$compile_rc" "$ic_rc"
      continue
    fi
    if [ -f "$src.stderr-contains" ] && ! grep -qF -f "$src.stderr-contains" "$work/ic.err"; then
      report_fail "$name" "diagnostic  expected text from $(basename "$src").stderr-contains not in interpreter stderr"
      sed -n '1,4p' "$work/ic.err" | sed 's/^/    ic  | /'
      continue
    fi
    echo "TB-PASS $name (expected compile failure, exit $compile_rc)"
    pass=$((pass + 1))
    continue
  fi

  # --- stage 2: run both --------------------------------------------------
  ( cd "$work" && ./p ) >"$work/ref.out" 2>"$work/ref.err"
  ref_rc=$?
  "$IC" "$src" >"$work/ic.out" 2>"$work/ic.err"
  ic_rc=$?

  if [ "$ic_rc" -ne "$ref_rc" ]; then
    report_fail "$name" "status  reference exit $ref_rc, interpreter exit $ic_rc"
    dump_case "$work" "$ref_rc" "$ic_rc"
    continue
  fi
  if ! cmp -s "$work/ref.out" "$work/ic.out"; then
    report_fail "$name" "stdout  bytes differ from the reference"
    dump_case "$work" "$ref_rc" "$ic_rc"
    continue
  fi
  if [ -f "$src.expected" ] && ! cmp -s "$src.expected" "$work/ic.out"; then
    report_fail "$name" "golden  stdout differs from $(basename "$src").expected"
    dump_case "$work" "$ref_rc" "$ic_rc"
    continue
  fi
  echo "TB-PASS $name (exit $ref_rc, $(wc -c <"$work/ref.out" | tr -d ' ') bytes identical)"
  pass=$((pass + 1))
done

echo "intercal differential: $pass passed, $fail failed"
[ "$fail" -eq 0 ] || { printf 'failed: %s\n' "${fail_names[*]}"; exit 1; }
