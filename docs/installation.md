# 📦 Installation Guide

This guide walks you through installing Zapret on your OpenWrt router step by step.

## 🔧 Prerequisites

### Hardware Requirements
- OpenWrt-compatible router
- Minimum 64MB RAM (128MB+ recommended)
- Minimum 16MB storage (32MB+ recommended)
- ARM, MIPS, or x86 architecture

### Software Requirements
- OpenWrt 21.02 or newer
- SSH access to your router
- Internet connectivity
- Root access

### Supported Devices
- **TP-Link**: Archer series, WR series
- **Netgear**: R6xxx series, R7xxx series
- **Linksys**: WRT series, EA series
- **ASUS**: RT-AC series, RT-AX series
- **GL.iNet**: GL-MT series, GL-AR series
- **Raspberry Pi**: with OpenWrt

## 🚀 Quick Installation

### Method 1: One-Line Install (Recommended)
```bash
curl -sSL https://raw.githubusercontent.com/SweDinamo/zapret/main/scripts/install.sh | sh
```

### Method 2: Manual Installation
```bash
# 1. Download the repository
wget https://github.com/SweDinamo/zapret/archive/main.zip
unzip main.zip
cd zapret-main

# 2. Run installation script
./scripts/install.sh

# 3. Configure
./scripts/configure.sh
```

### Method 3: Git Clone (For Development)
```bash
# Install git if not available
opkg update
opkg install git

# Clone repository
git clone https://github.com/SweDinamo/zapret.git
cd zapret

# Install
./scripts/install.sh
```

## 📋 Step-by-Step Installation

### Step 1: Prepare Your Router

1. **Update OpenWrt packages**:
   ```bash
   opkg update
   ```

2. **Check available space**:
   ```bash
   df -h
   ```
   Ensure you have at least 10MB free space.

3. **Install required dependencies**:
   ```bash
   opkg install iptables-mod-nfqueue kmod-nfnetlink-queue
   ```

### Step 2: Download and Install

1. **Download the installer**:
   ```bash
   wget -O /tmp/install.sh https://raw.githubusercontent.com/SweDinamo/zapret/main/scripts/install.sh
   chmod +x /tmp/install.sh
   ```

2. **Run the installer**:
   ```bash
   /tmp/install.sh
   ```

3. **Follow the installation prompts**.

### Step 3: Configuration

1. **Run the configuration script**:
   ```bash
   /opt/zapret/scripts/configure.sh
   ```

2. **Configure basic settings**:
   - Choose DPI bypass method
   - Set fragment size
   - Configure log level
   - Set number of threads

3. **Add domains to bypass**:
   ```bash
   echo "example.com" >> /etc/zapret/domains.txt
   echo "blocked-site.com" >> /etc/zapret/domains.txt
   ```

### Step 4: Start Services

1. **Enable and start Zapret**:
   ```bash
   /etc/init.d/zapret enable
   /etc/init.d/zapret start
   ```

2. **Verify installation**:
   ```bash
   /opt/zapret/scripts/monitor.sh --status
   ```

## 🔧 Advanced Installation Options

### Custom Installation Directory
```bash
INSTALL_DIR="/custom/path" ./scripts/install.sh
```

### Specific Version Installation
```bash
ZAPRET_VERSION="v1.2.3" ./scripts/install.sh
```

### Installation with Custom Configuration
```bash
# Create custom config before installation
mkdir -p /etc/zapret
cat > /etc/zapret/zapret.conf << EOF
MODE=nfqws
NFQWS_OPT="--dpi-desync=split"
FRAGMENT_SIZE=64
LOG_LEVEL=debug
EOF

# Run installer
./scripts/install.sh --use-existing-config
```

## 🛠️ Architecture-Specific Instructions

### ARM (most common)
```bash
# Standard installation works for most ARM routers
./scripts/install.sh
```

### MIPS
```bash
# May require different binary
ARCH=mips ./scripts/install.sh
```

### x86
```bash
# Standard installation
./scripts/install.sh
```

## 🔍 Troubleshooting Installation

### Common Issues

#### 1. Insufficient Space
**Error**: "No space left on device"
**Solution**:
```bash
# Clean package cache
opkg clean

# Remove unnecessary packages
opkg remove luci-app-* --force-depends

# Install to external storage
mount /dev/sda1 /mnt
INSTALL_DIR="/mnt/zapret" ./scripts/install.sh
```

#### 2. Missing Dependencies
**Error**: "Package not found"
**Solution**:
```bash
# Update package list
opkg update

# Manual dependency installation
opkg install kmod-ipt-conntrack
opkg install kmod-netfilter-netlink
opkg install iptables-mod-nfqueue
```

#### 3. Download Failures
**Error**: "Failed to download"
**Solution**:
```bash
# Check internet connectivity
ping 8.8.8.8

# Try different download method
curl -L -o zapret.tar.gz [URL]

# Use local installation
scp zapret.tar.gz root@router:/tmp/
```

#### 4. Permission Issues
**Error**: "Permission denied"
**Solution**:
```bash
# Ensure running as root
sudo su

# Fix permissions
chmod +x ./scripts/install.sh
```

### Verification Commands

```bash
# Check if zapret is installed
ls -la /opt/zapret/

# Check configuration files
ls -la /etc/zapret/

# Check service status
/etc/init.d/zapret status

# Check processes
ps | grep zapret

# Check firewall rules
iptables -L -n | grep NFQUEUE
```

## 📊 Post-Installation Steps

### 1. Configure Domains
```bash
# Edit domains file
vi /etc/zapret/domains.txt

# Add your domains
echo "blocked-site.com" >> /etc/zapret/domains.txt
```

### 2. Optimize Performance
```bash
# Edit configuration
vi /etc/zapret/zapret.conf

# Adjust settings for your hardware
THREADS=2  # For dual-core routers
FRAGMENT_SIZE=40  # Experiment with values
```

### 3. Set Up Monitoring
```bash
# Check status
/opt/zapret/scripts/monitor.sh --status

# View logs
/opt/zapret/scripts/monitor.sh --logs

# Monitor performance
/opt/zapret/scripts/monitor.sh --performance
```

### 4. Create Backup
```bash
# Create configuration backup
/opt/zapret/scripts/backup.sh create
```

## 🔄 Uninstallation

If you need to remove Zapret:

```bash
# Stop service
/etc/init.d/zapret stop
/etc/init.d/zapret disable

# Remove files
rm -rf /opt/zapret
rm -rf /etc/zapret
rm -f /etc/init.d/zapret
rm -f /etc/logrotate.d/zapret

# Remove firewall rules
iptables -F
iptables -t nat -F
iptables -t mangle -F
```

## 📞 Getting Help

- **Documentation**: Check other files in the `docs/` directory
- **Issues**: Report problems on GitHub Issues
- **Community**: Join discussions on GitHub Discussions
- **Logs**: Always check `/var/log/zapret.log` for error details

## 🔗 Next Steps

After installation:
1. Read the [Configuration Guide](configuration.md)
2. Review [Security Best Practices](security.md)
3. Set up [Performance Monitoring](performance.md)
4. Learn about [Troubleshooting](troubleshooting.md)