#!/usr/bin/env bash
source "$(dirname "$0")/helpers.sh"

make_stamped "$WORK/dest" 20270101-100000 20270102-100000
out="$("$BIN" verify "$WORK/dest" 2>/dev/null)"
assert_contains "$out" "OK     backup-20270101-100000.tar.gz" "good archive verifies"
assert_status 0 "verify exit code is 0 when all fine" "$BIN" verify "$WORK/dest"

# Corrupt one archive by appending bytes.
echo "junk" >> "$WORK/dest/backup-20270102-100000.tar.gz"
out="$("$BIN" verify "$WORK/dest" 2>/dev/null)"
assert_contains "$out" "FAIL   backup-20270102-100000.tar.gz" "corruption is detected"
assert_status 1 "verify exit code is 1 on corruption" "$BIN" verify "$WORK/dest"

# Missing checksum file.
rm "$WORK/dest/backup-20270101-100000.tar.gz.sha256"
out="$("$BIN" verify "$WORK/dest" 2>/dev/null)"
assert_contains "$out" "NOSUM  backup-20270101-100000.tar.gz" "missing checksum is reported"

# Restore refuses broken archives and works for good ones.
assert_status 1 "restore refuses a corrupt archive" "$BIN" restore "$WORK/dest/backup-20270102-100000.tar.gz" "$WORK/out1"
assert_no_file "$WORK/out1/src/a.txt"

make_stamped "$WORK/dest2" 20270105-100000
"$BIN" restore "$WORK/dest2/backup-20270105-100000.tar.gz" "$WORK/out2" 2>/dev/null
assert_eq "hello" "$(cat "$WORK/out2/src/a.txt")" "restore brings the file back"
assert_eq "world" "$(cat "$WORK/out2/src/docs/b.txt")" "restore brings sub-folder files back"
assert_status 1 "restore of unknown archive fails" "$BIN" restore "$WORK/none.tar.gz" "$WORK/out3"
finish
