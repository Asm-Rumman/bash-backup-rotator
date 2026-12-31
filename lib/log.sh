#!/usr/bin/env bash
# Small logging helpers. Messages go to stderr so stdout stays clean for data.

log_info()  { printf 'INFO  %s\n' "$*" >&2; }
log_warn()  { printf 'WARN  %s\n' "$*" >&2; }
log_error() { printf 'ERROR %s\n' "$*" >&2; }

# die MESSAGE [CODE] - print an error and exit.
die() {
  log_error "$1"
  exit "${2:-1}"
}
