#!/bin/bash

#####################################
# Zapret Update Script
# Update zapret to latest version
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

INSTALL_DIR="/opt/zapret"
CONFIG_DIR="/etc/zapret"
BACKUP_SCRIPT="$(dirname "$0")/backup.sh"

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

check_current_version() {
    if [ -f "$INSTALL_DIR/zapret" ]; then
        log "Current zapret installation found"
        # This would check actual version if zapret supported --version
        # For now, we'll just check if the binary exists
        return 0
    else
        error "Zapret is not installed. Please run ./scripts/install.sh first."
    fi
}

create_backup() {
    log "Creating backup before update..."
    
    if [ -x "$BACKUP_SCRIPT" ]; then
        "$BACKUP_SCRIPT" create
    else
        warn "Backup script not found, creating manual backup..."
        
        local backup_file="/tmp/zapret-update-backup-$(date +%Y%m%d_%H%M%S).tar.gz"
        tar -czf "$backup_file" -C / etc/zapret opt/zapret etc/init.d/zapret 2>/dev/null || true
        log "Manual backup created: $backup_file"
    fi
}

download_latest() {
    log "Downloading latest zapret version..."
    
    # This would download from actual zapret releases
    # For now, we'll simulate the process
    local zapret_url="https://github.com/bol-van/zapret/releases/latest/download/zapret-openwrt.tar.gz"
    
    if command -v wget >/dev/null 2>&1; then
        wget -O /tmp/zapret-latest.tar.gz "$zapret_url" || error "Failed to download zapret"
    elif command -v curl >/dev/null 2>&1; then
        curl -L -o /tmp/zapret-latest.tar.gz "$zapret_url" || error "Failed to download zapret"
    else
        error "Neither wget nor curl found. Please install one of them."
    fi
    
    log "Download completed"
}

stop_service() {
    log "Stopping zapret service..."
    
    if /etc/init.d/zapret status >/dev/null 2>&1; then
        /etc/init.d/zapret stop
        sleep 2
    fi
    
    # Kill any remaining processes
    pkill zapret 2>/dev/null || true
    sleep 1
}

install_update() {
    log "Installing update..."
    
    # Backup current binary
    if [ -f "$INSTALL_DIR/zapret" ]; then
        cp "$INSTALL_DIR/zapret" "$INSTALL_DIR/zapret.backup"
    fi
    
    # Extract new version
    tar -xzf /tmp/zapret-latest.tar.gz -C "$INSTALL_DIR" || error "Failed to extract update"
    chmod +x "$INSTALL_DIR/zapret"
    
    # Clean up
    rm /tmp/zapret-latest.tar.gz
    
    log "Update installed successfully"
}

start_service() {
    log "Starting zapret service..."
    
    /etc/init.d/zapret start
    sleep 2
    
    # Verify service started
    if /etc/init.d/zapret status >/dev/null 2>&1; then
        log "Service started successfully"
    else
        warn "Service may not have started properly"
        return 1
    fi
}

verify_update() {
    log "Verifying update..."
    
    # Check if binary exists and is executable
    if [ -x "$INSTALL_DIR/zapret" ]; then
        log "Binary check: OK"
    else
        error "Binary check failed"
    fi
    
    # Check if service is running
    if pgrep zapret >/dev/null; then
        log "Process check: OK"
    else
        warn "Process not running"
    fi
    
    # Test basic functionality (if possible)
    log "Update verification completed"
}

rollback() {
    log "Rolling back to previous version..."
    
    # Stop current service
    /etc/init.d/zapret stop 2>/dev/null || true
    pkill zapret 2>/dev/null || true
    
    # Restore backup binary
    if [ -f "$INSTALL_DIR/zapret.backup" ]; then
        mv "$INSTALL_DIR/zapret.backup" "$INSTALL_DIR/zapret"
        chmod +x "$INSTALL_DIR/zapret"
        log "Binary restored from backup"
    else
        error "No backup binary found for rollback"
    fi
    
    # Start service
    /etc/init.d/zapret start
    
    log "Rollback completed"
}

show_help() {
    echo "Zapret Update Tool"
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Commands:"
    echo "  update               Update to latest version (default)"
    echo "  check                Check current version"
    echo "  rollback             Rollback to previous version"
    echo "  help                 Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 update"
    echo "  $0 check"
    echo "  $0 rollback"
}

main() {
    local command="${1:-update}"
    
    case "$command" in
        update)
            log "Starting zapret update process..."
            check_current_version
            create_backup
            download_latest
            stop_service
            install_update
            
            if start_service; then
                verify_update
                log "Update completed successfully!"
            else
                warn "Service failed to start, rolling back..."
                rollback
                error "Update failed, rolled back to previous version"
            fi
            ;;
        check)
            check_current_version
            log "Current installation verified"
            ;;
        rollback)
            rollback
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