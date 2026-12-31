#!/usr/bin/env bash
# Settings with defaults. A config file (KEY=VALUE lines) can override them.

KEEP_DAILY="${KEEP_DAILY:-7}"
KEEP_WEEKLY="${KEEP_WEEKLY:-4}"
ARCHIVE_PREFIX="${ARCHIVE_PREFIX:-backup}"

# is_number VALUE - true for 0 or a positive whole number.
is_number() { [[ "$1" =~ ^[0-9]+$ ]]; }

# load_config FILE - read only known keys, never execute the file.
load_config() {
  local file="$1" key value
  [[ -f "$file" ]] || die "Config file not found: $file"
  while IFS='=' read -r key value; do
    key="${key//[[:space:]]/}"
    [[ -z "$key" || "$key" == \#* ]] && continue
    value="${value%%#*}"
    value="${value//[[:space:]]/}"
    case "$key" in
      KEEP_DAILY|KEEP_WEEKLY|ARCHIVE_PREFIX) printf -v "$key" '%s' "$value" ;;
      *) log_warn "Ignoring unknown config key: $key" ;;
    esac
  done < "$file"
}

validate_config() {
  is_number "$KEEP_DAILY"  || die "KEEP_DAILY must be a whole number (got '$KEEP_DAILY')"
  is_number "$KEEP_WEEKLY" || die "KEEP_WEEKLY must be a whole number (got '$KEEP_WEEKLY')"
  [[ "$ARCHIVE_PREFIX" =~ ^[A-Za-z0-9_]+$ ]] || die "ARCHIVE_PREFIX may only contain letters, digits and _"
}
