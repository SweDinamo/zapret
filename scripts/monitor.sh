#!/bin/bash

#####################################
# Zapret Monitoring Script
# System monitoring and diagnostics
# Author: SweDinamo
# License: MIT
#####################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
PURPLE='\033[0;35m'
NC='\033[0m'

CONFIG_DIR="/etc/zapret"
LOG_FILE="/var/log/zapret.log"
INSTALL_LOG="/var/log/zapret-install.log"

print_header() {
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║                            Zapret Monitor Tool                              ║${NC}"
    echo -e "${BLUE}║                         System Status & Diagnostics                         ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

show_status() {
    print_header
    echo -e "${CYAN}=== Service Status ===${NC}"
    
    # Check if zapret service is running
    if /etc/init.d/zapret status >/dev/null 2>&1; then
        echo -e "${GREEN}✅ Zapret service: RUNNING${NC}"
    else
        echo -e "${RED}❌ Zapret service: STOPPED${NC}"
    fi
    
    # Check process
    local pid=$(pgrep zapret || echo "")
    if [ -n "$pid" ]; then
        echo -e "${GREEN}✅ Zapret process: PID $pid${NC}"
        
        # Memory usage
        local mem=$(ps -o pid,vsz,rss,comm -p "$pid" | tail -n 1)
        echo -e "${BLUE}   Memory usage: $(echo "$mem" | awk '{print $3}') KB${NC}"
        
        # CPU usage (approximate)
        local cpu=$(ps -o pid,pcpu,comm -p "$pid" | tail -n 1 | awk '{print $2}')
        echo -e "${BLUE}   CPU usage: ${cpu}%${NC}"
    else
        echo -e "${RED}❌ Zapret process: NOT RUNNING${NC}"
    fi
    
    echo ""
    echo -e "${CYAN}=== Configuration ===${NC}"
    
    # Check configuration files
    if [ -f "$CONFIG_DIR/zapret.conf" ]; then
        echo -e "${GREEN}✅ Configuration file: EXISTS${NC}"
        local domains_count=$(grep -v '^#' "$CONFIG_DIR/domains.txt" 2>/dev/null | grep -v '^$' | wc -l || echo 0)
        echo -e "${BLUE}   Configured domains: $domains_count${NC}"
    else
        echo -e "${RED}❌ Configuration file: MISSING${NC}"
    fi
    
    if [ -f "$CONFIG_DIR/domains.txt" ]; then
        echo -e "${GREEN}✅ Domains file: EXISTS${NC}"
    else
        echo -e "${RED}❌ Domains file: MISSING${NC}"
    fi
    
    if [ -f "$CONFIG_DIR/firewall.sh" ]; then
        echo -e "${GREEN}✅ Firewall script: EXISTS${NC}"
    else
        echo -e "${RED}❌ Firewall script: MISSING${NC}"
    fi
    
    echo ""
    echo -e "${CYAN}=== Network Configuration ===${NC}"
    
    # Check firewall rules
    local nfqueue_rules=$(iptables -L -n | grep -c "NFQUEUE" || echo 0)
    if [ "$nfqueue_rules" -gt 0 ]; then
        echo -e "${GREEN}✅ NFQUEUE rules: $nfqueue_rules active${NC}"
    else
        echo -e "${RED}❌ NFQUEUE rules: NONE ACTIVE${NC}"
    fi
    
    # Check kernel modules
    if lsmod | grep -q nfnetlink_queue; then
        echo -e "${GREEN}✅ Kernel module: nfnetlink_queue loaded${NC}"
    else
        echo -e "${RED}❌ Kernel module: nfnetlink_queue NOT loaded${NC}"
    fi
    
    # Check network interfaces
    echo -e "${BLUE}   Active interfaces:${NC}"
    ip addr show | grep -E "^[0-9]+:" | while read line; do
        local iface=$(echo "$line" | cut -d: -f2 | xargs)
        local state=$(echo "$line" | grep -o "state [A-Z]*" | cut -d' ' -f2)
        if [ "$state" = "UP" ]; then
            echo -e "     ${GREEN}$iface: $state${NC}"
        else
            echo -e "     ${YELLOW}$iface: $state${NC}"
        fi
    done
}

show_logs() {
    local lines="${1:-50}"
    
    echo -e "${CYAN}=== Recent Zapret Logs (last $lines lines) ===${NC}"
    
    if [ -f "$LOG_FILE" ]; then
        tail -n "$lines" "$LOG_FILE" | while read line; do
            if echo "$line" | grep -q "ERROR"; then
                echo -e "${RED}$line${NC}"
            elif echo "$line" | grep -q "WARN"; then
                echo -e "${YELLOW}$line${NC}"
            elif echo "$line" | grep -q "INFO"; then
                echo -e "${GREEN}$line${NC}"
            else
                echo "$line"
            fi
        done
    else
        warn "Log file not found: $LOG_FILE"
    fi
    
    if [ -f "$INSTALL_LOG" ]; then
        echo ""
        echo -e "${CYAN}=== Installation Log (last 10 lines) ===${NC}"
        tail -n 10 "$INSTALL_LOG"
    fi
}

show_performance() {
    echo -e "${CYAN}=== Performance Metrics ===${NC}"
    
    # System load
    local load=$(cat /proc/loadavg | cut -d' ' -f1-3)
    echo -e "${BLUE}System load: $load${NC}"
    
    # Memory usage
    local mem_info=$(free -m)
    local mem_total=$(echo "$mem_info" | awk '/^Mem:/ {print $2}')
    local mem_used=$(echo "$mem_info" | awk '/^Mem:/ {print $3}')
    local mem_percent=$((mem_used * 100 / mem_total))
    echo -e "${BLUE}Memory usage: ${mem_used}MB / ${mem_total}MB (${mem_percent}%)${NC}"
    
    # CPU information
    local cpu_count=$(nproc)
    local cpu_model=$(grep "model name" /proc/cpuinfo | head -n1 | cut -d: -f2 | xargs)
    echo -e "${BLUE}CPU: $cpu_count cores - $cpu_model${NC}"
    
    # Disk usage
    local disk_usage=$(df -h / | tail -n1 | awk '{print $3 "/" $2 " (" $5 ")"}')
    echo -e "${BLUE}Disk usage: $disk_usage${NC}"
    
    # Network statistics
    echo ""
    echo -e "${CYAN}=== Network Statistics ===${NC}"
    
    if command -v ss >/dev/null 2>&1; then
        local tcp_connections=$(ss -t | wc -l)
        echo -e "${BLUE}Active TCP connections: $tcp_connections${NC}"
    fi
    
    # Interface statistics
    local main_iface=$(ip route | grep default | awk '{print $5}' | head -n1)
    if [ -n "$main_iface" ]; then
        local rx_bytes=$(cat "/sys/class/net/$main_iface/statistics/rx_bytes" 2>/dev/null || echo 0)
        local tx_bytes=$(cat "/sys/class/net/$main_iface/statistics/tx_bytes" 2>/dev/null || echo 0)
        local rx_mb=$((rx_bytes / 1024 / 1024))
        local tx_mb=$((tx_bytes / 1024 / 1024))
        echo -e "${BLUE}Interface $main_iface: RX ${rx_mb}MB, TX ${tx_mb}MB${NC}"
    fi
    
    # Zapret specific metrics
    if pgrep zapret >/dev/null; then
        echo ""
        echo -e "${CYAN}=== Zapret Process Metrics ===${NC}"
        local pid=$(pgrep zapret)
        local proc_info=$(ps -o pid,vsz,rss,pcpu,etime,comm -p "$pid" | tail -n1)
        echo -e "${BLUE}Process info: $proc_info${NC}"
        
        # File descriptors
        if [ -d "/proc/$pid/fd" ]; then
            local fd_count=$(ls "/proc/$pid/fd" | wc -l)
            echo -e "${BLUE}Open file descriptors: $fd_count${NC}"
        fi
    fi
}

test_connectivity() {
    echo -e "${CYAN}=== Connectivity Tests ===${NC}"
    
    # Test DNS resolution
    local test_domains=("google.com" "cloudflare.com" "8.8.8.8")
    
    for domain in "${test_domains[@]}"; do
        if nslookup "$domain" >/dev/null 2>&1; then
            echo -e "${GREEN}✅ DNS resolution: $domain${NC}"
        else
            echo -e "${RED}❌ DNS resolution: $domain${NC}"
        fi
    done
    
    # Test HTTP connectivity
    local test_urls=("http://httpbin.org/ip" "https://httpbin.org/ip")
    
    for url in "${test_urls[@]}"; do
        if command -v wget >/dev/null 2>&1; then
            if wget -q --spider --timeout=10 "$url" 2>/dev/null; then
                echo -e "${GREEN}✅ HTTP test: $url${NC}"
            else
                echo -e "${RED}❌ HTTP test: $url${NC}"
            fi
        elif command -v curl >/dev/null 2>&1; then
            if curl -s --max-time 10 "$url" >/dev/null 2>&1; then
                echo -e "${GREEN}✅ HTTP test: $url${NC}"
            else
                echo -e "${RED}❌ HTTP test: $url${NC}"
            fi
        fi
    done
    
    # Test configured domains
    if [ -f "$CONFIG_DIR/domains.txt" ]; then
        echo ""
        echo -e "${CYAN}=== Configured Domains Test ===${NC}"
        
        grep -v '^#' "$CONFIG_DIR/domains.txt" 2>/dev/null | grep -v '^$' | head -5 | while read domain; do
            if [ -n "$domain" ]; then
                if nslookup "$domain" >/dev/null 2>&1; then
                    echo -e "${GREEN}✅ Domain: $domain${NC}"
                else
                    echo -e "${RED}❌ Domain: $domain${NC}"
                fi
            fi
        done
    fi
}

show_firewall_rules() {
    echo -e "${CYAN}=== Firewall Rules ===${NC}"
    
    echo -e "${BLUE}NFQUEUE rules:${NC}"
    iptables -L -n --line-numbers | grep NFQUEUE || echo "No NFQUEUE rules found"
    
    echo ""
    echo -e "${BLUE}NAT rules:${NC}"
    iptables -t nat -L -n --line-numbers | head -20
    
    echo ""
    echo -e "${BLUE}Mangle rules:${NC}"
    iptables -t mangle -L -n --line-numbers | head -10
}

watch_logs() {
    echo -e "${CYAN}=== Live Log Monitoring ===${NC}"
    echo "Press Ctrl+C to stop..."
    echo ""
    
    if [ -f "$LOG_FILE" ]; then
        tail -f "$LOG_FILE" | while read line; do
            if echo "$line" | grep -q "ERROR"; then
                echo -e "${RED}$line${NC}"
            elif echo "$line" | grep -q "WARN"; then
                echo -e "${YELLOW}$line${NC}"
            elif echo "$line" | grep -q "INFO"; then
                echo -e "${GREEN}$line${NC}"
            else
                echo "$line"
            fi
        done
    else
        error "Log file not found: $LOG_FILE"
    fi
}

show_help() {
    echo "Zapret Monitor Tool"
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  --status, -s           Show service status (default)"
    echo "  --logs, -l [LINES]     Show recent logs (default: 50 lines)"
    echo "  --performance, -p      Show performance metrics"
    echo "  --test, -t             Test connectivity"
    echo "  --firewall, -f         Show firewall rules"
    echo "  --watch, -w            Watch logs in real-time"
    echo "  --all, -a              Show all information"
    echo "  --help, -h             Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 --status"
    echo "  $0 --logs 100"
    echo "  $0 --all"
}

main() {
    local command="${1:-status}"
    local param="$2"
    
    case "$command" in
        --status|-s|status)
            show_status
            ;;
        --logs|-l|logs)
            show_logs "${param:-50}"
            ;;
        --performance|-p|performance)
            show_performance
            ;;
        --test|-t|test)
            test_connectivity
            ;;
        --firewall|-f|firewall)
            show_firewall_rules
            ;;
        --watch|-w|watch)
            watch_logs
            ;;
        --all|-a|all)
            show_status
            echo ""
            show_performance
            echo ""
            test_connectivity
            echo ""
            show_firewall_rules
            ;;
        --help|-h|help)
            show_help
            ;;
        *)
            echo "Unknown command: $command"
            echo "Use --help for usage information."
            exit 1
            ;;
    esac
}

main "$@"