#!/usr/bin/env bash
# Runs every tests/test_*.sh file and reports the total.
cd "$(dirname "$0")" || exit 1
failed=0
for t in test_*.sh; do
  bash "$t" || failed=$((failed + 1))
done
if [[ "$failed" -eq 0 ]]; then echo "All test files passed."; else echo "$failed test file(s) failed."; fi
[[ "$failed" -eq 0 ]]
