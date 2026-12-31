#!/usr/bin/env bash
source "$(dirname "$0")/helpers.sh"

make_source "$WORK/src"
out="$(BACKUP_NOW=20270110-093000 "$BIN" create "$WORK/src" "$WORK/dest" 2>/dev/null)"
assert_eq "$WORK/dest/backup-20270110-093000.tar.gz" "$out" "create prints the archive path"
assert_file "$WORK/dest/backup-20270110-093000.tar.gz"
assert_file "$WORK/dest/backup-20270110-093000.tar.gz.sha256"

listing="$(tar -tzf "$WORK/dest/backup-20270110-093000.tar.gz")"
assert_contains "$listing" "src/a.txt" "archive holds the files"
assert_contains "$listing" "src/docs/b.txt" "archive keeps sub-folders"

assert_status 1 "same timestamp is refused" env BACKUP_NOW=20270110-093000 "$BIN" create "$WORK/src" "$WORK/dest"
assert_status 1 "missing source fails" "$BIN" create "$WORK/nope" "$WORK/dest"
assert_status 2 "create without arguments fails" "$BIN" create
assert_eq "backup-20270110-093000.tar.gz" "$("$BIN" list "$WORK/dest" 2>/dev/null)" "list shows the archive"

out="$(ARCHIVE_PREFIX=site BACKUP_NOW=20270111-000000 "$BIN" create "$WORK/src" "$WORK/dest" 2>/dev/null)"
assert_contains "$out" "site-20270111-000000.tar.gz" "custom prefix"
finish
