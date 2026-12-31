#!/usr/bin/env bash
# Tiny test helpers. Each test file sources this, runs checks, then calls finish.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="$ROOT/bin/backup-rotate"
PASS=0
FAIL=0
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

pass() { PASS=$((PASS + 1)); }
fail() { FAIL=$((FAIL + 1)); printf '  FAIL: %s\n' "$1"; }

assert_eq() {  # assert_eq EXPECTED ACTUAL NAME
  if [[ "$1" == "$2" ]]; then pass; else fail "$3 (expected '$1', got '$2')"; fi
}
assert_contains() {  # assert_contains TEXT NEEDLE NAME
  if [[ "$1" == *"$2"* ]]; then pass; else fail "$3 (missing '$2' in '$1')"; fi
}
assert_file() { if [[ -f "$1" ]]; then pass; else fail "file missing: $1"; fi; }
assert_no_file() { if [[ ! -e "$1" ]]; then pass; else fail "file should not exist: $1"; fi; }
assert_status() {  # assert_status EXPECTED_CODE NAME COMMAND...
  local expected="$1" name="$2"; shift 2
  "$@" >/dev/null 2>&1
  assert_eq "$expected" "$?" "$name"
}

# make_source DIR - a small folder with two files.
make_source() {
  mkdir -p "$1/docs"
  echo "hello" > "$1/a.txt"
  echo "world" > "$1/docs/b.txt"
}

# make_stamped DEST STAMP... - create one archive per timestamp.
make_stamped() {
  local dest="$1" stamp; shift
  make_source "$WORK/src"
  for stamp in "$@"; do BACKUP_NOW="$stamp" "$BIN" create "$WORK/src" "$dest" >/dev/null 2>&1; done
}

finish() {
  printf '%s: %d passed, %d failed\n' "$(basename "$0")" "$PASS" "$FAIL"
  [[ "$FAIL" -eq 0 ]]
}
