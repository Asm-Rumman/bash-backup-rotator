# bash-backup-rotator

A Bash toolkit that makes **checksummed `tar.gz` backups** of a folder and removes old ones with a simple **daily + weekly retention** rule. It is plain Bash plus `tar`, `sha256sum` and `date` (GNU/Linux), with no other dependencies.

This is a learning project written for a portfolio. It has only been run on Linux (Ubuntu-style GNU tools).

## Problem it solves

Copying a folder every day fills the disk, and nobody notices a corrupted backup until the day they need it. This tool writes a SHA-256 checksum next to every archive, can verify all archives in one command, refuses to restore an archive that fails its check, and keeps the disk tidy by pruning old archives by rule.

## Features

- `create`: timestamped archive `backup-YYYYmmdd-HHMMSS.tar.gz` plus a `.sha256` file
- `list`: archives, oldest first
- `verify`: OK / FAIL / NOSUM per archive, non-zero exit code if anything is wrong
- `prune`: keep the newest `KEEP_DAILY` archives and the newest archive of each of the last `KEEP_WEEKLY` ISO weeks; `--dry-run` shows what would go
- `restore`: verifies the checksum first, then extracts
- Settings from environment variables or a config file; the config file is parsed, never executed
- Files in the backup folder that are not archives are never touched

## Tech stack

Bash 4+ (uses `mapfile` and associative arrays), GNU `tar`, `sha256sum`, `date -d`, `find`, `sort`.

## Project structure

```
bash-backup-rotator/
├── bin/backup-rotate      # command-line entry point
├── lib/
│   ├── archive.sh         # create, list, verify, restore
│   ├── checksum.sh        # SHA-256 sidecar files
│   ├── config.sh          # defaults, config file, validation
│   ├── log.sh             # log and die helpers
│   └── rotate.sh          # retention rules and pruning
├── config/example.conf
├── tests/                 # plain-Bash test files and a runner
├── docs/usage.md
├── Makefile               # make test, make lint
└── LICENSE
```

## Setup

```bash
git clone https://github.com/Asm-Rumman/bash-backup-rotator.git
cd bash-backup-rotator
chmod +x bin/backup-rotate
```

## Usage

```bash
bin/backup-rotate create ~/Documents/reports ~/backups
bin/backup-rotate list ~/backups
bin/backup-rotate verify ~/backups
KEEP_DAILY=7 KEEP_WEEKLY=4 bin/backup-rotate prune ~/backups --dry-run
bin/backup-rotate --config config/example.conf prune ~/backups
bin/backup-rotate restore ~/backups/backup-20270110-093000.tar.gz ~/restored
```

Example: `create` prints the path of the new archive, for instance `/home/you/backups/backup-20270110-093000.tar.gz`. `verify` prints one line per archive such as `OK     backup-20270110-093000.tar.gz`. `prune --dry-run` prints lines like `would remove backup-20270101-100000.tar.gz` and a final count.

To run it every night, add a cron line such as `30 1 * * * /path/to/bin/backup-rotate create /data /backups && /path/to/bin/backup-rotate prune /backups`.

More detail is in [docs/usage.md](docs/usage.md).

## Running the tests

```bash
make test        # or: bash tests/run_tests.sh
```

The tests set `BACKUP_NOW` to fake timestamps, so they run in a temporary folder and finish in a second or two. There are 40 checks across five test files.

## Limitations and next steps

- Needs GNU `date` and `sha256sum` (not tested on macOS or BSD)
- Archives are not encrypted and are not copied to another machine
- The same-second timestamp rule means two backups in the same second are refused
- Ideas: `--exclude` patterns, a monthly retention tier, upload to a remote folder with `rsync`

## License

MIT
