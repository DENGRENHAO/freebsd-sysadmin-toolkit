# FreeBSD Sysadmin Toolkit

Three system-administration tools written in POSIX shell for FreeBSD: a ZFS snapshot-backup CLI, an FTP upload-policy monitor as an `rc.d` service, and a JSON-container decoder. Built for a FreeBSD systems-administration course.

## Tools

### [`zfs-backup/zfsbak`](zfs-backup/zfsbak) — ZFS snapshot backup CLI
A 200-line backup utility around ZFS snapshots with a full subcommand interface:

| Subcommand | Action |
|---|---|
| `zfsbak DATASET [ROTATION_CNT]` | Create a timestamped snapshot; keep only the newest `ROTATION_CNT` (snapshot rotation) |
| `zfsbak -l\|--list [DATASET\|ID]` | List snapshots |
| `zfsbak -d\|--delete [DATASET\|ID...]` | Delete snapshots (`zfs destroy`) |
| `zfsbak -e\|--export DATASET [ID]` | Export a snapshot to a `zstd`-compressed stream (`zfs send \| zstd`) |
| `zfsbak -i\|--import FILE DATASET` | Restore a dataset from an exported stream (`zstd -d \| zfs recv`) |

Argument parsing uses `getopt` with long options; snapshot rotation prunes the oldest snapshots past the retention count.

### [`ftp-upload-monitor/`](ftp-upload-monitor) — FTP upload policy enforcement
A FreeBSD **`rc.d` service** (`ftp_watchd`, using `rc.subr` / `load_rc_config` / `run_rc_command`) paired with an upload hook (`uploadscript.sh`) that detects policy-violating uploads (e.g. `.exe` files), quarantines them into a hidden directory, maps the uploading user, and logs the violation via `logger` to syslog and a violation log.

### [`json-unpack/json-unpack.sh`](json-unpack/json-unpack.sh) — JSON container decoder
A CLI (`getopts`-based) that parses a JSON-packed container, base64-decodes embedded files to reconstruct a file tree, and emits a summary as CSV, TSV, or JSON:

```
json-unpack.sh -i INPUT -o OUTPUT_DIR [-c csv|tsv] [-j]
```

## Concepts demonstrated

ZFS administration (snapshots, send/recv, rotation), FreeBSD service scripting (`rc.d`/`rc.subr`), syslog integration, POSIX shell CLI design (`getopt`/`getopts`, long options), and stream compression with `zstd`.

## Context

Coursework for Computer System Administration at NYCU (Fall 2022), taught by Prof. Meng-Hsun Tsai. Cleaned up and documented for release.
