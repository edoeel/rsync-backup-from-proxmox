#!/bin/bash

# ⚙️ Configuration: defaults, then optional local overrides
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! source "$SCRIPT_DIR/config.default.sh"; then
    echo "❌ ERROR: Failed to load config.default.sh. Exiting."
    exit 1
fi

if [ -f "$SCRIPT_DIR/config.local.sh" ]; then
    if ! source "$SCRIPT_DIR/config.local.sh"; then
        echo "❌ ERROR: Failed to load config.local.sh. Exiting."
        exit 1
    fi
fi

ensure_trailing_slash() {
    local path="$1"
    if [[ "${path: -1}" != "/" ]]; then
        echo "${path}/"
    else
        echo "$path"
    fi
}

REMOTE_BACKUP_PATH=$(ensure_trailing_slash "$REMOTE_BACKUP_PATH")
LOCAL_BACKUP_PATH=$(ensure_trailing_slash "$LOCAL_BACKUP_PATH")

echo "Remote path set to: $REMOTE_BACKUP_PATH"
echo "Local path set to: $LOCAL_BACKUP_PATH"

echo "🔍 Checking configuration and local destination path..."

if [ ! -d "$LOCAL_BACKUP_PATH" ]; then
    echo "⚠️ Local directory not found. Attempting to create $LOCAL_BACKUP_PATH..."
    if mkdir -p "$LOCAL_BACKUP_PATH"; then
        echo "✅ Directory created successfully."
    else
        echo "❌ ERROR: Failed to create the local directory. Exiting."
        exit 1
    fi
fi

echo "🚀 Starting incremental sync of Proxmox backups from $PROXMOX_HOST..."
echo "--------------------------------------------------------"

# The rsync command:
# -a: Archive mode (preserves permissions, ownership, timestamps, etc.)
# -v: Verbose (shows files being transferred)
# -z: Compress file data during transfer
# --progress: Shows file transfer progress

rsync -avz --progress "$PROXMOX_USER@$PROXMOX_HOST:$REMOTE_BACKUP_PATH" "$LOCAL_BACKUP_PATH"

EXIT_STATUS=$?
echo "--------------------------------------------------------"

if [ $EXIT_STATUS -eq 0 ]; then
    echo "🎉 Backup sync completed successfully."
elif [ $EXIT_STATUS -eq 23 ]; then
    echo "⚠️ Sync completed, but some files could not be transferred (error 23). Check connection."
else
    echo "❌ CRITICAL ERROR: Backup sync failed with exit code $EXIT_STATUS."
    echo "Troubleshooting tip: Check SSH keys, user permissions, and network connectivity."
fi
