#!/usr/bin/env bash
source "$(dirname "$0")/helpers.sh"

# 10 daily archives, 2027-01-01 .. 2027-01-10 (Friday .. Sunday: weeks 53/2026, 01, 02).
stamps=()
for d in 01 02 03 04 05 06 07 08 09 10; do stamps+=("202701${d}-100000"); done
make_stamped "$WORK/dest" "${stamps[@]}"

# Dry run changes nothing.
out="$(KEEP_DAILY=3 KEEP_WEEKLY=0 "$BIN" prune "$WORK/dest" --dry-run 2>/dev/null)"
assert_contains "$out" "would remove backup-20270101-100000.tar.gz" "dry run lists victims"
assert_contains "$out" "7 archive(s) would be removed" "dry run counts"
assert_eq "10" "$("$BIN" list "$WORK/dest" 2>/dev/null | wc -l | tr -d ' ')" "dry run keeps everything"

# Daily only: the newest 3 survive, with checksum files deleted for the rest.
KEEP_DAILY=3 KEEP_WEEKLY=0 "$BIN" prune "$WORK/dest" >/dev/null 2>&1
assert_eq "3" "$("$BIN" list "$WORK/dest" 2>/dev/null | wc -l | tr -d ' ')" "three archives left"
assert_eq "backup-20270108-100000.tar.gz" "$("$BIN" list "$WORK/dest" 2>/dev/null | head -1)" "oldest survivor is the 8th"
assert_no_file "$WORK/dest/backup-20270101-100000.tar.gz.sha256"
assert_file "$WORK/dest/backup-20270110-100000.tar.gz.sha256"
finish
