# 🔒 Security Guide

This guide covers security best practices for deploying and maintaining Zapret on OpenWrt routers.

## 🛡️ Security Overview

### Security Principles

1. **Principle of Least Privilege**: Grant minimum necessary permissions
2. **Defense in Depth**: Multiple layers of security
3. **Regular Updates**: Keep system and software updated
4. **Monitoring**: Continuous security monitoring
5. **Incident Response**: Prepared response procedures

## 🔐 Access Control

### SSH Hardening

#### Disable Password Authentication
```bash
# Edit SSH configuration
vi /etc/config/dropbear

# Set password authentication to 0
config dropbear
    option PasswordAuth '0'
    option RootPasswordAuth '0'
    option Port '22022'  # Change default port
```

#### SSH Key Authentication
```bash
# Generate SSH key pair (on client)
ssh-keygen -t ed25519 -f ~/.ssh/openwrt_key

# Copy public key to router
scp ~/.ssh/openwrt_key.pub root@192.168.1.1:/tmp/

# On router, add to authorized keys
cat /tmp/openwrt_key.pub >> /etc/dropbear/authorized_keys
chmod 600 /etc/dropbear/authorized_keys
```

#### SSH Configuration Hardening
```bash
# Create custom SSH config
cat > /etc/ssh/sshd_config_custom << EOF
Port 22022
Protocol 2
PermitRootLogin prohibit-password
PubkeyAuthentication yes
PasswordAuthentication no
ChallengeResponseAuthentication no
UsePAM no
X11Forwarding no
AllowTcpForwarding no
ClientAliveInterval 300
ClientAliveCountMax 2
MaxAuthTries 3
LoginGraceTime 30
EOF
```

### Web Interface Security

#### Disable LuCI (if not needed)
```bash
/etc/init.d/uhttpd stop
/etc/init.d/uhttpd disable
```

#### Secure LuCI Access
```bash
# Change default port
vi /etc/config/uhttpd
# Change port from 80 to custom port

# Enable HTTPS only
config uhttpd 'main'
    option redirect_https '1'
    option rfc1918_filter '1'
```

## 🔥 Firewall Security

### Basic Firewall Hardening

#### Default Deny Policy
```bash
# Set default policies
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# Allow established connections
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
```

#### Essential Rules
```bash
# Allow loopback
iptables -A INPUT -i lo -j ACCEPT

# Allow SSH (custom port)
iptables -A INPUT -p tcp --dport 22022 -j ACCEPT

# Allow DHCP
iptables -A INPUT -p udp --dport 67:68 -j ACCEPT

# Allow DNS
iptables -A INPUT -p udp --dport 53 -j ACCEPT
iptables -A INPUT -p tcp --dport 53 -j ACCEPT
```

### Zapret-Specific Security

#### Isolate Zapret Traffic
```bash
# Create separate chain for zapret
iptables -N ZAPRET_CHAIN

# Send zapret traffic to separate chain
iptables -A FORWARD -p tcp --dport 443 -j ZAPRET_CHAIN
iptables -A ZAPRET_CHAIN -j NFQUEUE --queue-num 200
```

#### Rate Limiting
```bash
# Rate limit NFQUEUE processing
iptables -A FORWARD -p tcp --dport 443 -m limit --limit 1000/sec -j NFQUEUE --queue-num 200
iptables -A FORWARD -p tcp --dport 443 -j DROP
```

#### DDoS Protection
```bash
# Limit connection rate
iptables -A INPUT -p tcp --dport 22022 -m conntrack --ctstate NEW -m limit --limit 3/min --limit-burst 3 -j ACCEPT
iptables -A INPUT -p tcp --dport 22022 -j DROP

# SYN flood protection
iptables -A INPUT -p tcp --syn -m limit --limit 1/s --limit-burst 3 -j ACCEPT
iptables -A INPUT -p tcp --syn -j DROP
```

## 📁 File System Security

### Configuration Protection

#### Secure File Permissions
```bash
# Protect configuration files
chmod 600 /etc/zapret/zapret.conf
chmod 644 /etc/zapret/domains.txt
chmod 700 /etc/zapret/
chown root:root /etc/zapret/*

# Protect scripts
chmod 755 /opt/zapret/scripts/*.sh
chown root:root /opt/zapret/scripts/*.sh
```

#### Configuration Encryption
```bash
# Encrypt sensitive configuration
opkg install gnupg

# Encrypt config file
gpg --cipher-algo AES256 --compress-algo 1 --symmetric --output /etc/zapret/zapret.conf.gpg /etc/zapret/zapret.conf

# Decrypt when needed
gpg --decrypt /etc/zapret/zapret.conf.gpg > /etc/zapret/zapret.conf
```

### Log Security

#### Secure Log Files
```bash
# Set proper permissions
chmod 640 /var/log/zapret.log
chown root:adm /var/log/zapret.log

# Create log directory with restrictions
mkdir -p /var/log/zapret
chmod 750 /var/log/zapret
chown root:adm /var/log/zapret
```

#### Log Rotation Security
```bash
# Secure logrotate configuration
cat > /etc/logrotate.d/zapret << EOF
/var/log/zapret/*.log {
    daily
    rotate 30
    compress
    delaycompress
    missingok
    notifempty
    create 640 root adm
    postrotate
        /etc/init.d/zapret reload
    endscript
}
EOF

chmod 644 /etc/logrotate.d/zapret
```

## 🔍 Monitoring and Detection

### Security Monitoring

#### Monitor Access Attempts
```bash
#!/bin/bash
# Monitor failed SSH attempts
grep "Failed password" /var/log/auth.log | tail -10

# Monitor successful logins
grep "Accepted" /var/log/auth.log | tail -10

# Check for unusual activity
netstat -tuln | grep LISTEN
```

#### Intrusion Detection
```bash
#!/bin/bash
# Simple intrusion detection script

# Check for suspicious processes
ps aux | grep -v grep | grep -E "(nc|netcat|nmap|tcpdump)"

# Check for unusual network connections
netstat -an | grep -E "(ESTABLISHED|LISTEN)" | grep -v ":22\|:53\|:80\|:443"

# Check file modifications
find /etc /opt -name "*.conf" -mtime -1 -type f
```

### Log Analysis

#### Security Log Analysis Script
```bash
#!/bin/bash
# Security log analysis

echo "=== Security Report $(date) ==="

echo "=== Failed SSH Attempts ==="
grep "Failed password" /var/log/auth.log | awk '{print $1, $2, $3, $9, $11}' | sort | uniq -c | sort -nr

echo "=== Successful SSH Logins ==="
grep "Accepted" /var/log/auth.log | awk '{print $1, $2, $3, $9, $11}' | sort | uniq -c

echo "=== Firewall Drops ==="
grep "DROP" /var/log/kernel.log | tail -10

echo "=== Zapret Security Events ==="
grep -E "(ERROR|WARN|security)" /var/log/zapret.log | tail -10
```

## 🛡️ Network Security

### Network Segmentation

#### VLAN Configuration
```bash
# Create management VLAN
vconfig add eth0 100
ifconfig eth0.100 192.168.100.1 netmask 255.255.255.0

# Firewall rules for VLAN isolation
iptables -A FORWARD -i eth0.100 -o eth0 -j DROP
iptables -A FORWARD -i eth0 -o eth0.100 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
```

#### Guest Network Isolation
```bash
# Create guest network rules
iptables -A FORWARD -i guest -o lan -j DROP
iptables -A FORWARD -i guest -o wan -j ACCEPT
```

### DNS Security

#### Secure DNS Configuration
```bash
# Use secure DNS servers
cat > /etc/config/dhcp << EOF
config dnsmasq
    option domainneeded '1'
    option boguspriv '1'
    option filterwin2k '0'
    option localise_queries '1'
    option rebind_protection '1'
    option rebind_localhost '1'
    option local '/lan/'
    option domain 'lan'
    option expandhosts '1'
    option nonegcache '0'
    option authoritative '1'
    option readethers '1'
    option leasefile '/tmp/dhcp.leases'
    option resolvfile '/tmp/resolv.conf.auto'
    list server '1.1.1.1'
    list server '1.0.0.1'
    list server '8.8.8.8'
    list server '8.8.4.4'
EOF
```

#### DNS Filtering
```bash
# Block malicious domains
cat > /etc/dnsmasq.d/security.conf << EOF
# Block malicious domains
address=/malware.com/127.0.0.1
address=/phishing.com/127.0.0.1
address=/botnet.com/127.0.0.1
EOF
```

## 🔐 Encryption and Privacy

### TLS Security

#### Certificate Management
```bash
# Generate self-signed certificate for local services
openssl req -x509 -newkey rsa:4096 -keyout /etc/ssl/private/router.key -out /etc/ssl/certs/router.crt -days 365 -nodes

# Set proper permissions
chmod 600 /etc/ssl/private/router.key
chmod 644 /etc/ssl/certs/router.crt
```

#### Strong Cipher Configuration
```bash
# Configure strong TLS ciphers
cat > /etc/ssl/cipher.conf << EOF
ssl_ciphers ECDHE-RSA-AES256-GCM-SHA384:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-SHA384:ECDHE-RSA-AES128-SHA256;
ssl_protocols TLSv1.2 TLSv1.3;
ssl_prefer_server_ciphers on;
EOF
```

### Privacy Protection

#### MAC Address Randomization
```bash
# Enable MAC address randomization for client devices
cat > /etc/config/wireless << EOF
config wifi-iface 'default_radio0'
    option device 'radio0'
    option network 'lan'
    option mode 'ap'
    option ssid 'OpenWrt'
    option encryption 'psk2'
    option key 'your_password'
    option macfilter 'deny'
    option maclist ''
EOF
```

#### Traffic Analysis Protection
```bash
# Add traffic obfuscation
iptables -t mangle -A POSTROUTING -p tcp --tcp-flags SYN,RST SYN -j TCPMSS --clamp-mss-to-pmtu
iptables -t mangle -A POSTROUTING -o pppoe-wan -p tcp --tcp-flags SYN,RST SYN -j TCPMSS --set-mss 1412
```

## 🚨 Incident Response

### Security Incident Handling

#### Incident Detection
```bash
#!/bin/bash
# Automated incident detection

# Check for unauthorized access
if grep -q "POSSIBLE BREAK-IN ATTEMPT" /var/log/auth.log; then
    echo "ALERT: Possible break-in attempt detected"
    # Send alert or take action
fi

# Check for configuration changes
if find /etc -name "*.conf" -mmin -60 | grep -q .; then
    echo "ALERT: Configuration files modified in last hour"
fi
```

#### Emergency Response
```bash
#!/bin/bash
# Emergency lockdown script

# Block all incoming traffic
iptables -P INPUT DROP
iptables -F INPUT
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# Stop non-essential services
/etc/init.d/uhttpd stop
/etc/init.d/samba stop

# Enable emergency access only
iptables -A INPUT -s 192.168.1.100 -p tcp --dport 22 -j ACCEPT

echo "Emergency lockdown activated"
```

### Backup and Recovery

#### Security-Focused Backup
```bash
#!/bin/bash
# Security backup script

BACKUP_DIR="/tmp/security_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

# Backup critical security files
cp -r /etc/dropbear "$BACKUP_DIR/"
cp -r /etc/ssl "$BACKUP_DIR/"
cp /etc/passwd "$BACKUP_DIR/"
cp /etc/shadow "$BACKUP_DIR/"
cp /etc/config/firewall "$BACKUP_DIR/"

# Encrypt backup
tar -czf "${BACKUP_DIR}.tar.gz" -C /tmp "$(basename "$BACKUP_DIR")"
gpg --symmetric --cipher-algo AES256 "${BACKUP_DIR}.tar.gz"

# Clean up
rm -rf "$BACKUP_DIR" "${BACKUP_DIR}.tar.gz"
```

## 📊 Security Auditing

### Regular Security Audits

#### Security Checklist
```bash
#!/bin/bash
# Security audit script

echo "=== OpenWrt Security Audit ==="

# Check for default passwords
if grep -q "root:" /etc/passwd && ! grep -q "root:!" /etc/shadow; then
    echo "WARNING: Root password may be default"
fi

# Check SSH configuration
if grep -q "PasswordAuth.*yes" /etc/config/dropbear; then
    echo "WARNING: Password authentication enabled"
fi

# Check firewall status
if ! iptables -L | grep -q "DROP"; then
    echo "WARNING: Firewall may not be properly configured"
fi

# Check for unnecessary services
netstat -tuln | grep -E ":23|:80|:21|:25"

# Check file permissions
find /etc -name "*.conf" -perm /o+w -type f

echo "Audit completed"
```

### Vulnerability Assessment

#### Network Scanning
```bash
# Install nmap
opkg install nmap

# Scan for open ports
nmap -sS localhost

# Check for vulnerable services
nmap -sV -sC localhost
```

## 🔧 Security Maintenance

### Regular Maintenance Tasks

#### Weekly Security Tasks
```bash
#!/bin/bash
# Weekly security maintenance

# Update package lists
opkg update

# Check for security updates
opkg list-upgradable | grep -i security

# Rotate logs
logrotate -f /etc/logrotate.conf

# Check disk space
df -h | awk '$5 > 80 {print "WARNING: "$0}'

# Backup security configurations
./scripts/backup.sh create
```

#### Monthly Security Review
```bash
#!/bin/bash
# Monthly security review

# Review user accounts
cat /etc/passwd

# Check for unusual files
find / -type f -perm -4000 -o -perm -2000 2>/dev/null

# Review firewall rules
iptables -L -n --line-numbers

# Check system integrity
md5sum /etc/passwd /etc/shadow /etc/config/*
```

## 📞 Security Resources

### Emergency Contacts
- **System Administrator**: admin@example.com
- **Security Team**: security@example.com
- **ISP Support**: +1-800-XXX-XXXX

### Security References
- [OpenWrt Security Guidelines](https://openwrt.org/docs/guide-user/security/security)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)
- [OWASP Security Guidelines](https://owasp.org/)

### Security Tools
- **Vulnerability Scanners**: Nmap, OpenVAS
- **Log Analysis**: ELK Stack, Graylog
- **Intrusion Detection**: Suricata, Snort
- **Network Monitoring**: Nagios, Zabbix

---

**Remember**: Security is an ongoing process, not a one-time setup. Regular monitoring, updates, and audits are essential for maintaining a secure environment.