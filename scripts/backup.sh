#!/bin/bash

#####################################
# Zapret Backup Script
# Configuration backup and restore
# Author: SweDinamo
# License: MIT
#####################################

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

CONFIG_DIR="/etc/zapret"
BACKUP_DIR="/tmp/zapret-backup"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="/tmp/zapret-backup-${TIMESTAMP}.tar.gz"

log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

create_backup() {
    log "Creating backup of Zapret configuration..."
    
    if [ ! -d "$CONFIG_DIR" ]; then
        error "Configuration directory not found: $CONFIG_DIR"
    fi
    
    mkdir -p "$BACKUP_DIR"
    
    # Copy configuration files
    cp -r "$CONFIG_DIR" "$BACKUP_DIR/"
    
    # Copy init script
    if [ -f "/etc/init.d/zapret" ]; then
        mkdir -p "$BACKUP_DIR/init.d"
        cp "/etc/init.d/zapret" "$BACKUP_DIR/init.d/"
    fi
    
    # Copy logrotate configuration
    if [ -f "/etc/logrotate.d/zapret" ]; then
        mkdir -p "$BACKUP_DIR/logrotate.d"
        cp "/etc/logrotate.d/zapret" "$BACKUP_DIR/logrotate.d/"
    fi
    
    # Create backup archive
    tar -czf "$BACKUP_FILE" -C "$BACKUP_DIR" .
    rm -rf "$BACKUP_DIR"
    
    log "Backup created: $BACKUP_FILE"
    log "Backup size: $(du -h "$BACKUP_FILE" | cut -f1)"
}

restore_backup() {
    local backup_file="$1"
    
    if [ ! -f "$backup_file" ]; then
        error "Backup file not found: $backup_file"
    fi
    
    log "Restoring backup from: $backup_file"
    
    # Stop zapret service
    if /etc/init.d/zapret status >/dev/null 2>&1; then
        log "Stopping Zapret service..."
        /etc/init.d/zapret stop
    fi
    
    # Extract backup
    mkdir -p "$BACKUP_DIR"
    tar -xzf "$backup_file" -C "$BACKUP_DIR"
    
    # Restore configuration files
    if [ -d "$BACKUP_DIR/zapret" ]; then
        log "Restoring configuration files..."
        cp -r "$BACKUP_DIR/zapret"/* "$CONFIG_DIR/"
    fi
    
    # Restore init script
    if [ -f "$BACKUP_DIR/init.d/zapret" ]; then
        log "Restoring init script..."
        cp "$BACKUP_DIR/init.d/zapret" "/etc/init.d/zapret"
        chmod +x "/etc/init.d/zapret"
    fi
    
    # Restore logrotate configuration
    if [ -f "$BACKUP_DIR/logrotate.d/zapret" ]; then
        log "Restoring logrotate configuration..."
        cp "$BACKUP_DIR/logrotate.d/zapret" "/etc/logrotate.d/zapret"
    fi
    
    # Clean up
    rm -rf "$BACKUP_DIR"
    
    log "Backup restored successfully"
    log "You can start Zapret with: /etc/init.d/zapret start"
}

list_backups() {
    log "Available backups in /tmp:"
    
    local backups=$(find /tmp -name "zapret-backup-*.tar.gz" -type f 2>/dev/null || true)
    
    if [ -z "$backups" ]; then
        warn "No backups found in /tmp"
    else
        echo "$backups" | while read backup; do
            local size=$(du -h "$backup" | cut -f1)
            local date=$(echo "$backup" | grep -o '[0-9]\{8\}_[0-9]\{6\}')
            local formatted_date=$(echo "$date" | sed 's/\([0-9]\{4\}\)\([0-9]\{2\}\)\([0-9]\{2\}\)_\([0-9]\{2\}\)\([0-9]\{2\}\)\([0-9]\{2\}\)/\1-\2-\3 \4:\5:\6/')
            echo -e "${BLUE}$backup${NC} (${size}, ${formatted_date})"
        done
    fi
}

show_help() {
    echo "Zapret Backup Tool"
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  create, backup           Create a new backup"
    echo "  restore [FILE]           Restore from backup file"
    echo "  list, ls                 List available backups"
    echo "  help                     Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 create"
    echo "  $0 restore /tmp/zapret-backup-20231201_120000.tar.gz"
    echo "  $0 list"
}

main() {
    local command="${1:-help}"
    
    case "$command" in
        create|backup)
            create_backup
            ;;
        restore)
            local backup_file="$2"
            if [ -z "$backup_file" ]; then
                error "Please specify backup file to restore"
            fi
            restore_backup "$backup_file"
            ;;
        list|ls)
            list_backups
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo "Unknown command: $command"
            show_help
            exit 1
            ;;
    esac
}

main "$@"