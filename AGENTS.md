# AGENTS.md

Bash tool that incrementally syncs Proxmox VE backups to a local Linux machine with `rsync` over SSH.

## Files

- `sync.sh`: the whole program. Loads the configuration, creates the destination directory, runs `rsync` and reports the result.
- `config.default.sh`: default values, tracked by git. Uses `SCRIPT_DIR`, which `sync.sh` sets before sourcing it.
- `config.local.sh`: optional personal overrides, ignored by git. Sourced after the defaults.
- `bkp/`: default backup destination, ignored by git. Holds many GB of real backups.

## Rules

- Linux only: do not add Windows, PowerShell or macOS support or instructions.
- Never commit personal data (local paths, usernames, hosts). It belongs in `config.local.sh`, not in `sync.sh` or `config.default.sh`.
- Never delete, move or modify anything in `bkp/`.
- Do not add `--delete` to `rsync` unless explicitly asked: old local backups may no longer exist on the server.
- When adding a configuration variable, give it a default in `config.default.sh` and document it in `README.md`.
- Code, comments, script messages and documentation are in English.

## Testing

There is no test suite. Do not run `./sync.sh` as a test: it connects to the real server and can transfer many GB.

- Check the syntax: `bash -n sync.sh && bash -n config.default.sh`.
- To check the behavior, copy `sync.sh` and `config.default.sh` to a temporary directory and run the copy with a stub `rsync` first in `PATH`.
