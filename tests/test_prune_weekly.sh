#!/usr/bin/env bash
source "$(dirname "$0")/helpers.sh"

# 2027 ISO weeks: Jan 1-3 = week 53 (of 2026), Jan 4-10 = week 01, Jan 11-17 = week 02.
make_stamped "$WORK/dest" 20270101-100000 20270103-100000 20270104-100000 20270107-100000 20270111-100000 20270112-100000

# KEEP_DAILY=1 keeps Jan 12; KEEP_WEEKLY=2 adds the newest archive of the next week back (Jan 7)
# while Jan 12 already represents week 02.
KEEP_DAILY=1 KEEP_WEEKLY=2 "$BIN" prune "$WORK/dest" >/dev/null 2>&1
left="$("$BIN" list "$WORK/dest" 2>/dev/null | tr '\n' ' ')"
assert_eq "backup-20270107-100000.tar.gz backup-20270112-100000.tar.gz " "$left" "weekly rule keeps newest of each week"

# Running prune again changes nothing (idempotent).
out="$(KEEP_DAILY=1 KEEP_WEEKLY=2 "$BIN" prune "$WORK/dest" 2>/dev/null)"
assert_contains "$out" "0 archive(s) removed" "second prune removes nothing"

# KEEP_DAILY=0 and KEEP_WEEKLY=0 would delete everything; that is allowed explicitly.
KEEP_DAILY=0 KEEP_WEEKLY=0 "$BIN" prune "$WORK/dest" >/dev/null 2>&1
assert_eq "0" "$("$BIN" list "$WORK/dest" 2>/dev/null | wc -l | tr -d ' ')" "zero limits remove all"

# Other files in the folder are never touched.
make_stamped "$WORK/dest2" 20270101-100000 20270102-100000
echo keep > "$WORK/dest2/notes.txt"
KEEP_DAILY=1 KEEP_WEEKLY=0 "$BIN" prune "$WORK/dest2" >/dev/null 2>&1
assert_file "$WORK/dest2/notes.txt"
finish
