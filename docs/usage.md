# Usage guide

```
backup-rotate [--config FILE] COMMAND ...
```

| Command | Meaning |
|---|---|
| `create SRC DEST` | Archive folder `SRC` into `DEST` (created if missing) |
| `list DEST` | File names of archives, oldest first |
| `verify DEST` | Check each archive against its `.sha256`; exit 1 if any is not OK |
| `prune DEST [--dry-run]` | Delete archives outside the retention rules |
| `restore ARCHIVE TARGET` | Verify then extract into `TARGET` |

## Settings

| Name | Default | Meaning |
|---|---|---|
| `KEEP_DAILY` | 7 | Newest N archives are always kept |
| `KEEP_WEEKLY` | 4 | The newest archive of each of the last N ISO weeks is also kept |
| `ARCHIVE_PREFIX` | backup | Letters, digits and `_` only |
| `BACKUP_NOW` | (clock) | Fixed `YYYYmmdd-HHMMSS` stamp, used by the tests |

Environment variables are read first; a `--config` file overrides them.

## How retention works

1. The archives are sorted by the timestamp in their name.
2. The newest `KEEP_DAILY` archives are marked "keep".
3. Walking from newest to oldest, the first archive found in each ISO week is marked "keep", until `KEEP_WEEKLY` weeks have been collected.
4. Everything else, together with its `.sha256` file, is removed.

Setting both numbers to 0 removes every archive, so use `--dry-run` first.

## Exit codes

`0` success, `1` an error (message on stderr), `2` wrong usage.
