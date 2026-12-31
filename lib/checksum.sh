#!/usr/bin/env bash
# SHA-256 helpers. Each archive FILE gets a sidecar FILE.sha256 containing "<hash>  <basename>".

write_checksum() {
  local file="$1" dir base
  dir="$(dirname "$file")"
  base="$(basename "$file")"
  (cd "$dir" && sha256sum "$base" > "$base.sha256")
}

# verify_checksum FILE - returns 0 when the archive matches its sidecar file.
verify_checksum() {
  local file="$1" dir base
  dir="$(dirname "$file")"
  base="$(basename "$file")"
  [[ -f "$file.sha256" ]] || return 2
  (cd "$dir" && sha256sum --check --status "$base.sha256")
}
