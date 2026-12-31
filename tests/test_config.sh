#!/usr/bin/env bash
source "$(dirname "$0")/helpers.sh"

make_stamped "$WORK/dest" 20270101-100000 20270102-100000 20270103-100000
printf 'KEEP_DAILY=1  # only the newest\nKEEP_WEEKLY=0\nBOGUS=1\n' > "$WORK/my.conf"
err="$("$BIN" --config "$WORK/my.conf" prune "$WORK/dest" 2>&1 >/dev/null)"
assert_contains "$err" "Ignoring unknown config key: BOGUS" "unknown keys are warned about"
assert_eq "1" "$("$BIN" list "$WORK/dest" 2>/dev/null | wc -l | tr -d ' ')" "config values are used"

assert_status 1 "missing config file fails" "$BIN" --config "$WORK/none.conf" list "$WORK/dest"
assert_status 1 "non-numeric KEEP_DAILY fails" env KEEP_DAILY=abc "$BIN" list "$WORK/dest"
assert_status 1 "bad prefix fails" env ARCHIVE_PREFIX='a b' "$BIN" list "$WORK/dest"

# A config file must never be executed.
printf 'KEEP_DAILY=2\n$(touch %s/pwned)\n' "$WORK" > "$WORK/evil.conf"
"$BIN" --config "$WORK/evil.conf" list "$WORK/dest" >/dev/null 2>&1
assert_no_file "$WORK/pwned"

assert_status 0 "help works" "$BIN" help
assert_status 2 "unknown command fails with 2" "$BIN" frobnicate
assert_status 2 "unknown prune option fails with 2" "$BIN" prune "$WORK/dest" --force
finish
