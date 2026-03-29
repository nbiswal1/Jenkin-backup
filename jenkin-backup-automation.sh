#!/bin/bash

# Exit immediately if a command fails
set -euo pipefail

# Variables
DATE=$(date +%F_%H-%M-%S)  # Timestamp with time to avoid overwriting
BACKUP_BASE="/home/ubuntu/backup"
BACKUP_DIR="$BACKUP_BASE/jenkin-$DATE"
BACKUP_TAR="$BACKUP_BASE/jenkin-$DATE.tar.gz"
JENKINS_SERVICE="jenkins.service"
JENKINS_HOME="/var/lib/jenkins"

# Logging function
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

log "Starting Jenkins backup..."

# Stop Jenkins safely
log "Stopping Jenkins service..."
sudo systemctl stop $JENKINS_SERVICE

# Create backup directory
log "Creating backup directory: $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"

# Copy Jenkins files preserving permissions
log "Copying Jenkins data..."
sudo rsync -a "$JENKINS_HOME/" "$BACKUP_DIR/"

# Start Jenkins service
log "Starting Jenkins service..."
sudo systemctl start $JENKINS_SERVICE

# Compress the backup
log "Compressing backup to $BACKUP_TAR..."
sudo tar -czf "$BACKUP_TAR" -C "$BACKUP_BASE" "jenkin-$DATE"

# Remove the temporary backup directory
log "Cleaning up temporary backup directory..."
sudo rm -rf "$BACKUP_DIR"

# Optional: Rotate old backups (keep last 7)
log "Rotating old backups, keeping last 7..."
ls -1tr "$BACKUP_BASE"/jenkin-*.tar.gz | head -n -7 | xargs -r rm -f

log "Jenkins backup completed successfully."
