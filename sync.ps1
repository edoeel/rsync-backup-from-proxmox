# ⚙️ Configuration
$PROXMOX_USER = "root"
$PROXMOX_HOST = "192.168.1.2"
$REMOTE_BACKUP_PATH = "/var/lib/vz/dump"
$LOCAL_BACKUP_PATH = "$env:USERPROFILE\Documents\Proxmox"

function Ensure-TrailingSlash {
    param([string]$Path)
    if ($Path -notmatch '/$') {
        return "$Path/"
    }
    return $Path
}

$REMOTE_BACKUP_PATH = Ensure-TrailingSlash -Path $REMOTE_BACKUP_PATH
$LOCAL_BACKUP_PATH = Ensure-TrailingSlash -Path $LOCAL_BACKUP_PATH

Write-Host "Remote path set to: $REMOTE_BACKUP_PATH"
Write-Host "Local path set to: $LOCAL_BACKUP_PATH"

Write-Host "🔍 Checking configuration and local destination path..."

if (-not (Test-Path -Path $LOCAL_BACKUP_PATH -PathType Container)) {
    Write-Host "⚠️ Local directory not found. Attempting to create $LOCAL_BACKUP_PATH..."
    try {
        New-Item -ItemType Directory -Path $LOCAL_BACKUP_PATH -Force | Out-Null
        Write-Host "✅ Directory created successfully."
    }
    catch {
        Write-Host "❌ ERROR: Failed to create the local directory. Exiting."
        exit 1
    }
}

Write-Host "🚀 Starting incremental sync of Proxmox backups from $PROXMOX_HOST..."
Write-Host "--------------------------------------------------------"

# Try to find rsync in various locations
$rsyncCmd = $null
$wslRsync = $false
$rsyncPaths = @(
    "rsync",
    "rsync.exe",
    "$env:ProgramFiles\Git\usr\bin\rsync.exe",
    "$env:ProgramFiles\Git\mingw64\bin\rsync.exe"
)

foreach ($path in $rsyncPaths) {
    if (Get-Command $path -ErrorAction SilentlyContinue) {
        $rsyncCmd = $path
        break
    }
}

# If rsync not found, try WSL
if (-not $rsyncCmd) {
    if (Get-Command wsl -ErrorAction SilentlyContinue) {
        $rsyncCmd = "wsl"
        $wslRsync = $true
    }
    else {
        Write-Host "❌ ERROR: rsync not found. Please install one of the following:"
        Write-Host "   - Git for Windows (includes rsync)"
        Write-Host "   - WSL (Windows Subsystem for Linux)"
        Write-Host "   - cwRsync or similar rsync port for Windows"
        exit 1
    }
}

# Build rsync command
if ($wslRsync) {
    # Convert Windows path to WSL path for local destination
    $wslLocalPath = $LOCAL_BACKUP_PATH -replace '^([A-Z]):', '/mnt/$1' -replace '\\', '/'
    $rsyncArgs = @("rsync", "-avz", "--progress", "$PROXMOX_USER@${PROXMOX_HOST}:$REMOTE_BACKUP_PATH", $wslLocalPath)
}
else {
    # Convert Windows path format for rsync.exe (Git Bash style)
    $rsyncLocalPath = $LOCAL_BACKUP_PATH -replace '\\', '/'
    if ($rsyncLocalPath -match '^([A-Z]):') {
        $drive = $Matches[1].ToLower()
        $rsyncLocalPath = "/$drive/$($rsyncLocalPath.Substring(3))"
    }
    $rsyncArgs = @("-avz", "--progress", "$PROXMOX_USER@${PROXMOX_HOST}:$REMOTE_BACKUP_PATH", $rsyncLocalPath)
}

# Execute rsync
if ($wslRsync) {
    $process = Start-Process -FilePath "wsl" -ArgumentList $rsyncArgs -NoNewWindow -Wait -PassThru
    $EXIT_STATUS = $process.ExitCode
}
else {
    & $rsyncCmd $rsyncArgs
    $EXIT_STATUS = $LASTEXITCODE
}

Write-Host "--------------------------------------------------------"

if ($EXIT_STATUS -eq 0) {
    Write-Host "🎉 Backup sync completed successfully."
}
elseif ($EXIT_STATUS -eq 23) {
    Write-Host "⚠️ Sync completed, but some files could not be transferred (error 23). Check connection."
}
else {
    Write-Host "❌ CRITICAL ERROR: Backup sync failed with exit code $EXIT_STATUS."
    Write-Host "Troubleshooting tip: Check SSH keys, user permissions, and network connectivity."
}

exit $EXIT_STATUS

