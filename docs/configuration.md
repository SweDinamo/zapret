# ⚙️ Configuration Guide

This comprehensive guide covers all aspects of configuring Zapret for optimal performance and security.

## 📋 Table of Contents

- [Basic Configuration](#basic-configuration)
- [Advanced Settings](#advanced-settings)
- [Domain Management](#domain-management)
- [Firewall Configuration](#firewall-configuration)
- [Performance Tuning](#performance-tuning)
- [Security Settings](#security-settings)
- [Troubleshooting](#troubleshooting)

## 🚀 Basic Configuration

### Configuration Files Overview

| File | Purpose | Location |
|------|---------|----------|
| `zapret.conf` | Main configuration | `/etc/zapret/zapret.conf` |
| `domains.txt` | Domain list | `/etc/zapret/domains.txt` |
| `firewall.sh` | Firewall rules | `/etc/zapret/firewall.sh` |

### Interactive Configuration

Run the configuration wizard:
```bash
./scripts/configure.sh
```

This will guide you through:
- DPI bypass method selection
- Fragment size configuration
- Log level setting
- Domain management
- Firewall rules setup

### Manual Configuration

Edit the main configuration file:
```bash
vi /etc/zapret/zapret.conf
```

## 🔧 Main Configuration Options

### Core Settings

```bash
# Operation mode
MODE=nfqws

# Basic DPI bypass options
NFQWS_OPT="--dpi-desync=fake"

# Domain list file
DOMAINS_FILE="/etc/zapret/domains.txt"

# Logging
LOG_LEVEL=info
LOG_FILE=/var/log/zapret.log

# Performance
NFQUEUE_NUM=200
THREADS=1
```

### DPI Bypass Methods

#### 1. Fake Packet Method
```bash
NFQWS_OPT="--dpi-desync=fake"
```
- **Best for**: Most common DPI systems
- **Pros**: High success rate, low resource usage
- **Cons**: May not work with advanced DPI

#### 2. Packet Splitting
```bash
NFQWS_OPT="--dpi-desync=split"
```
- **Best for**: Advanced DPI systems
- **Pros**: Very effective against sophisticated filters
- **Cons**: Higher resource usage

#### 3. Packet Disorder
```bash
NFQWS_OPT="--dpi-desync=disorder"
```
- **Best for**: State-based DPI systems
- **Pros**: Effective against stateful inspection
- **Cons**: May cause connection issues

#### 4. IP Fragmentation
```bash
NFQWS_OPT="--dpi-desync=ipfrag1"
# or
NFQWS_OPT="--dpi-desync=ipfrag2"
```
- **Best for**: DPI at IP layer
- **Pros**: Low-level bypass
- **Cons**: May affect network performance

#### 5. Fake Sequence
```bash
NFQWS_OPT="--dpi-desync=fakeseq"
```
- **Best for**: TCP sequence analysis DPI
- **Pros**: Effective against sequence-based detection
- **Cons**: Requires careful tuning

### Combined Methods

You can combine multiple methods:
```bash
NFQWS_OPT="--dpi-desync=fake,split --dpi-desync-ttl=8"
```

## 📝 Domain Management

### Adding Domains

#### Method 1: Direct Edit
```bash
echo "example.com" >> /etc/zapret/domains.txt
echo "subdomain.example.com" >> /etc/zapret/domains.txt
```

#### Method 2: Using Configuration Script
```bash
./scripts/configure.sh
# Select domain configuration option
```

#### Method 3: Bulk Import
```bash
# From file
cat domains_list.txt >> /etc/zapret/domains.txt

# From URL
curl -s https://example.com/blocked_domains.txt >> /etc/zapret/domains.txt
```

### Domain Patterns

#### Exact Domain
```
example.com
```

#### Subdomain Wildcards
```
*.example.com
```

#### Domain with Path
```
example.com/specific/path
```

#### Multiple Domains
```
# Social media
facebook.com
instagram.com
twitter.com

# Streaming
youtube.com
netflix.com
```

### Domain List Management

```bash
# View current domains
grep -v '^#' /etc/zapret/domains.txt | grep -v '^$'

# Count domains
grep -v '^#' /etc/zapret/domains.txt | grep -v '^$' | wc -l

# Remove domain
sed -i '/example.com/d' /etc/zapret/domains.txt

# Sort and deduplicate
sort /etc/zapret/domains.txt | uniq > /tmp/domains_clean.txt
mv /tmp/domains_clean.txt /etc/zapret/domains.txt
```

## 🔥 Firewall Configuration

### Automatic Firewall Setup

The installation script creates firewall rules automatically. To customize:

```bash
vi /etc/zapret/firewall.sh
```

### Manual Firewall Rules

#### For FORWARD Traffic (Router Mode)
```bash
# HTTP traffic
iptables -I FORWARD -p tcp --dport 80 -j NFQUEUE --queue-num 200

# HTTPS traffic
iptables -I FORWARD -p tcp --dport 443 -j NFQUEUE --queue-num 200

# Custom ports
iptables -I FORWARD -p tcp --dport 8080 -j NFQUEUE --queue-num 200
```

#### For OUTPUT Traffic (Local Mode)
```bash
# Local HTTP traffic
iptables -I OUTPUT -p tcp --dport 80 -j NFQUEUE --queue-num 200

# Local HTTPS traffic
iptables -I OUTPUT -p tcp --dport 443 -j NFQUEUE --queue-num 200
```

#### Domain-Specific Rules
```bash
# Target specific domains only
iptables -I FORWARD -p tcp --dport 443 -m string --string "example.com" --algo bm -j NFQUEUE --queue-num 200
```

### Advanced Firewall Options

#### MARK-based Routing
```bash
# Mark packets for special routing
iptables -t mangle -A PREROUTING -p tcp --dport 443 -j MARK --set-mark 0x1

# Route marked packets differently
ip rule add fwmark 0x1 table 100
ip route add default via 192.168.1.1 table 100
```

#### Connection Tracking
```bash
# Only process new connections
iptables -I FORWARD -p tcp --dport 443 -m conntrack --ctstate NEW -j NFQUEUE --queue-num 200
```

## ⚡ Performance Tuning

### Thread Configuration

```bash
# Single-core routers
THREADS=1

# Dual-core routers
THREADS=2

# Quad-core routers
THREADS=4
```

### Fragment Size Optimization

```bash
# Conservative (most compatible)
FRAGMENT_SIZE=40

# Balanced
FRAGMENT_SIZE=64

# Aggressive (may cause issues)
FRAGMENT_SIZE=128
```

### Memory Optimization

```bash
# Reduce memory usage
NFQWS_OPT="--queue-len=64"

# Default
NFQWS_OPT="--queue-len=1024"

# High throughput
NFQWS_OPT="--queue-len=4096"
```

### CPU Optimization

```bash
# Lower CPU usage
NFQWS_OPT="--dpi-desync-ttl=64 --dpi-desync-autottl"

# CPU affinity (for multi-core)
echo "1" > /proc/irq/*/smp_affinity
```

## 🔒 Security Settings

### Logging Configuration

```bash
# Minimal logging
LOG_LEVEL=error

# Standard logging
LOG_LEVEL=info

# Debug logging (verbose)
LOG_LEVEL=debug

# Custom log location
LOG_FILE=/var/log/zapret/zapret.log
```

### Access Control

```bash
# Restrict configuration access
chmod 600 /etc/zapret/zapret.conf
chown root:root /etc/zapret/zapret.conf

# Protect domains list
chmod 644 /etc/zapret/domains.txt
```

### Secure Defaults

```bash
# Disable unnecessary features
ENABLE_IPV6=0
ENABLE_RAW_SOCKETS=0

# Use secure ciphers only
TLS_CIPHERS="ECDHE-RSA-AES256-GCM-SHA384:ECDHE-RSA-AES128-GCM-SHA256"
```

## 🔍 Advanced Configuration

### Protocol-Specific Settings

#### HTTP Configuration
```bash
# HTTP-specific options
HTTP_FRAGMENT_SIZE=40
HTTP_DESYNC_METHOD=fake

# HTTP ports
HTTP_PORTS="80,8080,8088"
```

#### HTTPS Configuration
```bash
# HTTPS-specific options
HTTPS_FRAGMENT_SIZE=64
HTTPS_DESYNC_METHOD=split

# HTTPS ports
HTTPS_PORTS="443,8443,9443"
```

### Geographic Configuration

```bash
# Country-specific settings
if [ "$(curl -s ipinfo.io/country)" = "CN" ]; then
    NFQWS_OPT="--dpi-desync=fake,split"
elif [ "$(curl -s ipinfo.io/country)" = "RU" ]; then
    NFQWS_OPT="--dpi-desync=disorder"
else
    NFQWS_OPT="--dpi-desync=fake"
fi
```

### Time-Based Configuration

```bash
# Different settings for different times
HOUR=$(date +%H)
if [ "$HOUR" -ge 18 ] && [ "$HOUR" -le 23 ]; then
    # Peak hours - more aggressive
    NFQWS_OPT="--dpi-desync=split,fake"
else
    # Off-peak - standard
    NFQWS_OPT="--dpi-desync=fake"
fi
```

## 📊 Configuration Validation

### Test Configuration

```bash
# Validate configuration syntax
/opt/zapret/zapret --test-config

# Check firewall rules
iptables -L -n | grep NFQUEUE

# Test domain resolution
nslookup example.com

# Verify connectivity
curl -I https://example.com
```

### Configuration Backup

```bash
# Create backup
./scripts/backup.sh create

# Restore from backup
./scripts/backup.sh restore /tmp/zapret-backup-*.tar.gz
```

## 🔄 Dynamic Configuration

### Auto-Configuration Script

```bash
#!/bin/bash
# Auto-tune based on network conditions

# Test latency
LATENCY=$(ping -c 3 8.8.8.8 | grep avg | cut -d'/' -f5 | cut -d'.' -f1)

if [ "$LATENCY" -gt 100 ]; then
    # High latency - use conservative settings
    sed -i 's/FRAGMENT_SIZE=.*/FRAGMENT_SIZE=40/' /etc/zapret/zapret.conf
else
    # Low latency - use aggressive settings
    sed -i 's/FRAGMENT_SIZE=.*/FRAGMENT_SIZE=64/' /etc/zapret/zapret.conf
fi

# Restart service
/etc/init.d/zapret restart
```

## 🛠️ Configuration Examples

### Home Router Setup
```bash
MODE=nfqws
NFQWS_OPT="--dpi-desync=fake"
THREADS=1
FRAGMENT_SIZE=40
LOG_LEVEL=info
ENABLE_HTTPS=1
ENABLE_HTTP=1
```

### High-Performance Setup
```bash
MODE=nfqws
NFQWS_OPT="--dpi-desync=split,fake --queue-len=4096"
THREADS=4
FRAGMENT_SIZE=64
LOG_LEVEL=warning
ENABLE_HTTPS=1
ENABLE_HTTP=0
```

### Debug Setup
```bash
MODE=nfqws
NFQWS_OPT="--dpi-desync=fake --debug"
THREADS=1
FRAGMENT_SIZE=40
LOG_LEVEL=debug
LOG_FILE=/var/log/zapret-debug.log
```

## 🚨 Troubleshooting Configuration

### Common Issues

1. **Service won't start**: Check configuration syntax
2. **No bypass effect**: Verify domain list and firewall rules
3. **High CPU usage**: Reduce thread count or fragment size
4. **Connection timeouts**: Increase fragment size or change method

### Debug Commands

```bash
# Check configuration
./scripts/configure.sh --validate

# Monitor in real-time
./scripts/monitor.sh --watch

# Test specific domain
./scripts/test-domain.sh example.com
```

---

## 📞 Support

For configuration issues:
- Check the [Troubleshooting Guide](troubleshooting.md)
- Review [Performance Tuning](performance.md)
- Consult [Security Guide](security.md)