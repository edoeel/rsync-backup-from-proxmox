# Rsync backup from Proxmox

Bash script to incrementally sync Proxmox VE backups to a Linux machine using `rsync`.

## Prerequisites

1.  A Linux environment with `bash`.
2.  SSH access to the Proxmox server (key-based authentication is recommended).
3.  `rsync` installed on your local machine (usually pre-installed or available via your package manager).

## Setup

### 1. Clone the Repository
```bash
git clone https://github.com/edoeel/rsync-backup-from-proxmox.git
cd rsync-backup-from-proxmox
```

### 2. Configure the Script

Default values are in `config.default.sh`. To override them, create a `config.local.sh` file in the same directory, containing only the variables you want to change:

```bash
PROXMOX_HOST="192.168.1.10"
LOCAL_BACKUP_PATH="/path/to/your/local/backups"
```

`config.local.sh` is ignored by git, so your personal settings are never committed.

**Configuration Variables:**
- `PROXMOX_USER`: User for the Proxmox server (usually `root`).
- `PROXMOX_HOST`: IP address or hostname of the Proxmox server.
- `REMOTE_BACKUP_PATH`: Path to the backup directory on the Proxmox server.
- `LOCAL_BACKUP_PATH`: Path to the destination directory on your local machine (default: `bkp/` in the repository directory, ignored by git).

> [!NOTE]
> The script automatically handles trailing slashes for `REMOTE_BACKUP_PATH` and `LOCAL_BACKUP_PATH`, so you don't need to worry about adding them.

### 3. Make the Script Executable
```bash
chmod +x sync.sh
```

## Usage

```bash
./sync.sh
```

## How It Works

The script performs the following operations:
1. Verify and create the local backup directory if it doesn't exist
2. Use `rsync` with the following options:
   - `-a`: Archive mode (preserves permissions, ownership, timestamps, etc.)
   - `-v`: Verbose (shows files being transferred)
   - `-z`: Compress file data during transfer
   - `--progress`: Shows file transfer progress
3. Display appropriate success/error messages based on the exit code
