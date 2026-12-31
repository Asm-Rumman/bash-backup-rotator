#!/usr/bin/env bash
# Create, list, verify and restore archives.

# now_stamp - YYYYmmdd-HHMMSS, or $BACKUP_NOW when set (used by tests).
now_stamp() { printf '%s' "${BACKUP_NOW:-$(date +%Y%m%d-%H%M%S)}"; }

# create_archive SRC DEST - prints the new archive path.
create_archive() {
  local src="$1" dest="$2" file
  [[ -d "$src" ]] || die "Source folder not found: $src"
  mkdir -p "$dest" || die "Cannot create destination: $dest"
  file="$dest/${ARCHIVE_PREFIX}-$(now_stamp).tar.gz"
  [[ -e "$file" ]] && die "Archive already exists: $file"
  tar -czf "$file" -C "$(dirname "$src")" "$(basename "$src")" || die "tar failed for $src"
  write_checksum "$file"
  printf '%s\n' "$file"
}

# list_archives DEST - archive paths, oldest first (the timestamp sorts as text).
list_archives() {
  local dest="$1"
  [[ -d "$dest" ]] || die "Backup folder not found: $dest"
  find "$dest" -maxdepth 1 -type f -name "${ARCHIVE_PREFIX}-*.tar.gz" | sort
}

# archive_date FILE - the YYYY-MM-DD date taken from the file name.
archive_date() {
  local name
  name="$(basename "$1")"
  name="${name#${ARCHIVE_PREFIX}-}"
  printf '%s-%s-%s' "${name:0:4}" "${name:4:2}" "${name:6:2}"
}

# verify_all DEST - prints OK/FAIL/NOSUM per archive, returns 1 if any is not OK.
verify_all() {
  local file status=0 rc
  while IFS= read -r file; do
    [[ -z "$file" ]] && continue
    verify_checksum "$file"; rc=$?
    case "$rc" in
      0) printf 'OK     %s\n' "$(basename "$file")" ;;
      2) printf 'NOSUM  %s\n' "$(basename "$file")"; status=1 ;;
      *) printf 'FAIL   %s\n' "$(basename "$file")"; status=1 ;;
    esac
  done < <(list_archives "$1")
  return "$status"
}

# restore_archive ARCHIVE TARGET - verifies the checksum first, then extracts.
restore_archive() {
  local file="$1" target="$2"
  [[ -f "$file" ]] || die "Archive not found: $file"
  verify_checksum "$file" || die "Checksum check failed for $file; refusing to restore"
  mkdir -p "$target" || die "Cannot create target: $target"
  tar -xzf "$file" -C "$target" || die "tar could not extract $file"
}
