#!/usr/bin/env bash
# Retention rules: keep the newest KEEP_DAILY archives, plus the newest archive of each of
# the latest KEEP_WEEKLY ISO weeks. Everything else is pruned.

# select_keepers DEST - prints the archive paths that must be kept, one per line.
select_keepers() {
  local dest="$1" files=() f i n week
  declare -A seen_week=()
  mapfile -t files < <(list_archives "$dest")
  n=${#files[@]}
  # Daily rule: the newest KEEP_DAILY files.
  for (( i = n - 1; i >= 0 && i >= n - KEEP_DAILY; i-- )); do
    printf '%s\n' "${files[i]}"
  done
  # Weekly rule: walk from newest to oldest, keep the first file seen for each week.
  local weeks_kept=0
  for (( i = n - 1; i >= 0; i-- )); do
    f="${files[i]}"
    week="$(date -d "$(archive_date "$f")" +%G-%V 2>/dev/null)" || continue
    if [[ -z "${seen_week[$week]:-}" ]]; then
      seen_week[$week]=1
      if (( weeks_kept < KEEP_WEEKLY )); then
        printf '%s\n' "$f"
        weeks_kept=$((weeks_kept + 1))
      fi
    fi
  done
}

# prune_archives DEST [dry] - deletes archives not selected. Prints what it removes.
prune_archives() {
  local dest="$1" dry="${2:-}" keep f removed=0
  keep="$(select_keepers "$dest" | sort -u)"
  while IFS= read -r f; do
    [[ -z "$f" ]] && continue
    if ! grep -qxF -- "$f" <<< "$keep"; then
      if [[ "$dry" == "dry" ]]; then
        printf 'would remove %s\n' "$(basename "$f")"
      else
        rm -f -- "$f" "$f.sha256"
        printf 'removed %s\n' "$(basename "$f")"
      fi
      removed=$((removed + 1))
    fi
  done < <(list_archives "$dest")
  printf '%d archive(s) %s\n' "$removed" "$([[ "$dry" == "dry" ]] && echo 'would be removed' || echo 'removed')"
}
