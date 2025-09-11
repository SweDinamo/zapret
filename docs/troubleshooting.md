# 🛠️ Troubleshooting Guide

This guide helps you diagnose and solve common issues with Zapret on OpenWrt.

## 🔍 Quick Diagnostics

### Check System Status
```bash
./scripts/monitor.sh --status
```

### Common Diagnostic Commands
```bash
# Check if service is running
/etc/init.d/zapret status

# Check process
ps | grep zapret

# Check firewall rules
iptables -L -n | grep NFQUEUE

# Check logs
tail -f /var/log/zapret.log

# Check configuration
cat /etc/zapret/zapret.conf
```

## 🚨 Common Issues and Solutions

### 1. Service Won't Start

#### Symptoms
- Service fails to start
- No zapret process running
- Error messages in logs

#### Diagnosis
```bash
# Check detailed startup logs
journalctl -u zapret -f

# Check configuration syntax
/opt/zapret/zapret --test-config

# Check dependencies
lsmod | grep netfilter
```

#### Solutions

**Missing Dependencies:**
```bash
opkg update
opkg install iptables-mod-nfqueue kmod-nfnetlink-queue
```

**Configuration Errors:**
```bash
# Reset configuration
./scripts/configure.sh --reset
./scripts/configure.sh
```

**Permission Issues:**
```bash
chmod +x /opt/zapret/zapret
chown root:root /opt/zapret/zapret
```

### 2. No Bypass Effect

#### Symptoms
- Sites still blocked
- DPI still detecting traffic
- No change in connectivity

#### Diagnosis
```bash
# Check if domains are configured
cat /etc/zapret/domains.txt

# Check firewall rules
iptables -L -n --line-numbers | grep NFQUEUE

# Test connectivity
curl -I https://blocked-site.com
```

#### Solutions

**Missing Domains:**
```bash
echo "blocked-site.com" >> /etc/zapret/domains.txt
/etc/init.d/zapret restart
```

**Wrong Firewall Rules:**
```bash
# Reapply firewall rules
/etc/zapret/firewall.sh
```

**Wrong DPI Method:**
```bash
# Try different methods
vi /etc/zapret/zapret.conf
# Change NFQWS_OPT to different method
NFQWS_OPT="--dpi-desync=split"
/etc/init.d/zapret restart
```

### 3. High CPU Usage

#### Symptoms
- Router becomes slow
- High load average
- Zapret consuming too much CPU

#### Diagnosis
```bash
# Check CPU usage
top | grep zapret

# Check system load
cat /proc/loadavg

# Check thread count
ps -eLf | grep zapret | wc -l
```

#### Solutions

**Reduce Thread Count:**
```bash
vi /etc/zapret/zapret.conf
THREADS=1
/etc/init.d/zapret restart
```

**Optimize Fragment Size:**
```bash
vi /etc/zapret/zapret.conf
FRAGMENT_SIZE=64  # Increase from 40
/etc/init.d/zapret restart
```

**Use Less Aggressive Method:**
```bash
vi /etc/zapret/zapret.conf
NFQWS_OPT="--dpi-desync=fake"  # Instead of split
/etc/init.d/zapret restart
```

### 4. Memory Issues

#### Symptoms
- Out of memory errors
- System instability
- Zapret crashes

#### Diagnosis
```bash
# Check memory usage
free -m

# Check zapret memory usage
ps aux | grep zapret

# Check for memory leaks
cat /proc/meminfo
```

#### Solutions

**Reduce Queue Length:**
```bash
vi /etc/zapret/zapret.conf
NFQWS_OPT="--dpi-desync=fake --queue-len=64"
/etc/init.d/zapret restart
```

**Disable Logging:**
```bash
vi /etc/zapret/zapret.conf
LOG_LEVEL=error
/etc/init.d/zapret restart
```

### 5. Network Connectivity Issues

#### Symptoms
- Slow internet connection
- Timeouts
- Packet loss

#### Diagnosis
```bash
# Test ping
ping -c 10 8.8.8.8

# Check MTU
ip link show

# Test bandwidth
wget -O /dev/null http://speedtest.tele2.net/10MB.zip
```

#### Solutions

**Adjust Fragment Size:**
```bash
vi /etc/zapret/zapret.conf
FRAGMENT_SIZE=1200  # Close to MTU
/etc/init.d/zapret restart
```

**Disable for Local Traffic:**
```bash
# Remove OUTPUT rules
iptables -D OUTPUT -p tcp --dport 80 -j NFQUEUE --queue-num 200
iptables -D OUTPUT -p tcp --dport 443 -j NFQUEUE --queue-num 200
```

### 6. Firewall Rule Conflicts

#### Symptoms
- Rules not applying
- Unexpected traffic behavior
- Conflicts with other software

#### Diagnosis
```bash
# Check all iptables rules
iptables -L -n --line-numbers

# Check NAT rules
iptables -t nat -L -n

# Check mangle rules
iptables -t mangle -L -n
```

#### Solutions

**Clean Conflicting Rules:**
```bash
# Remove conflicting rules
iptables -D FORWARD [rule_number]

# Restart zapret
/etc/init.d/zapret restart
```

**Reorder Rules:**
```bash
# Put zapret rules first
iptables -I FORWARD 1 -p tcp --dport 443 -j NFQUEUE --queue-num 200
```

## 🔧 Advanced Troubleshooting

### Debug Mode

Enable debug logging:
```bash
vi /etc/zapret/zapret.conf
LOG_LEVEL=debug
NFQWS_OPT="--dpi-desync=fake --debug"
/etc/init.d/zapret restart

# Watch debug logs
tail -f /var/log/zapret.log
```

### Packet Capture

Capture packets for analysis:
```bash
# Install tcpdump
opkg install tcpdump

# Capture on interface
tcpdump -i br-lan -w /tmp/capture.pcap

# Analyze with specific filters
tcpdump -r /tmp/capture.pcap -n 'host blocked-site.com'
```

### Network Testing

Test different scenarios:
```bash
# Test without zapret
/etc/init.d/zapret stop
curl -I https://blocked-site.com

# Test with zapret
/etc/init.d/zapret start
curl -I https://blocked-site.com

# Test specific method
/opt/zapret/zapret --dpi-desync=split --test
```

## 📊 Performance Diagnostics

### Benchmarking

Test performance impact:
```bash
# Before zapret
/etc/init.d/zapret stop
wget -O /dev/null http://speedtest.tele2.net/100MB.zip

# After zapret
/etc/init.d/zapret start
wget -O /dev/null http://speedtest.tele2.net/100MB.zip
```

### Resource Monitoring

Monitor system resources:
```bash
# Watch CPU usage
watch 'top -n 1 | head -20'

# Monitor memory
watch 'free -m'

# Monitor network
watch 'cat /proc/net/dev'
```

## 🔍 Log Analysis

### Understanding Log Messages

**Normal Operation:**
```
[INFO] Zapret started successfully
[INFO] Processing packet for domain: example.com
[INFO] Applied desync method: fake
```

**Warning Messages:**
```
[WARN] High CPU usage detected
[WARN] Memory usage above threshold
[WARN] Packet queue full
```

**Error Messages:**
```
[ERROR] Failed to initialize netfilter queue
[ERROR] Configuration file not found
[ERROR] Permission denied
```

### Log Rotation

Configure log rotation:
```bash
vi /etc/logrotate.d/zapret

/var/log/zapret.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 644 root root
    postrotate
        /etc/init.d/zapret reload
    endscript
}
```

## 🛠️ Recovery Procedures

### Complete Reset

If all else fails:
```bash
# Stop service
/etc/init.d/zapret stop

# Remove all rules
iptables -F
iptables -t nat -F
iptables -t mangle -F

# Backup configuration
./scripts/backup.sh create

# Reinstall
rm -rf /opt/zapret /etc/zapret
./scripts/install.sh
./scripts/configure.sh
```

### Safe Mode

Start in safe mode for debugging:
```bash
# Start with minimal config
/opt/zapret/zapret --dpi-desync=fake --queue-num=200 --test-mode
```

### Rollback

Restore previous working configuration:
```bash
# List backups
./scripts/backup.sh list

# Restore
./scripts/backup.sh restore /tmp/zapret-backup-YYYYMMDD_HHMMSS.tar.gz
```

## 📞 Getting Help

### Information to Collect

When seeking help, provide:

1. **System Information:**
   ```bash
   cat /etc/openwrt_release
   uname -a
   free -m
   ```

2. **Zapret Configuration:**
   ```bash
   cat /etc/zapret/zapret.conf
   ```

3. **Error Logs:**
   ```bash
   tail -50 /var/log/zapret.log
   ```

4. **Network Information:**
   ```bash
   ip addr show
   iptables -L -n | grep NFQUEUE
   ```

### Debug Script

Use this comprehensive debug script:
```bash
#!/bin/bash
echo "=== Zapret Debug Information ==="
echo "Date: $(date)"
echo ""

echo "=== System Info ==="
cat /etc/openwrt_release
uname -a
free -m
echo ""

echo "=== Zapret Status ==="
/etc/init.d/zapret status
ps | grep zapret
echo ""

echo "=== Configuration ==="
cat /etc/zapret/zapret.conf
echo ""

echo "=== Domains ==="
head -20 /etc/zapret/domains.txt
echo ""

echo "=== Firewall Rules ==="
iptables -L -n | grep NFQUEUE
echo ""

echo "=== Recent Logs ==="
tail -20 /var/log/zapret.log
echo ""

echo "=== Network ==="
ip route show
echo ""
```

### Community Resources

- **GitHub Issues**: Report bugs and request features
- **Discussions**: Ask questions and share experiences
- **Wiki**: Community-maintained documentation
- **Telegram/Discord**: Real-time community support

## 🔄 Regular Maintenance

### Health Checks

Run regular health checks:
```bash
# Weekly health check script
#!/bin/bash
./scripts/monitor.sh --status > /tmp/zapret_health.log
if grep -q "ERROR\|FAILED" /tmp/zapret_health.log; then
    echo "Zapret health check failed" | mail -s "Zapret Alert" admin@example.com
fi
```

### Updates

Keep system updated:
```bash
# Update zapret
./scripts/update.sh

# Update system
opkg update && opkg upgrade
```

### Backups

Regular backups:
```bash
# Daily backup
./scripts/backup.sh create

# Weekly cleanup
find /tmp -name "zapret-backup-*" -mtime +7 -delete
```

---

Remember: Always test changes in a controlled environment before applying to production systems!