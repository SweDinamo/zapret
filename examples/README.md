# Zapret Examples

This directory contains practical examples and use cases for Zapret deployment.

## 📁 Examples Overview

| Directory | Description |
|-----------|-------------|
| `home-router/` | Home router setup examples |
| `enterprise/` | Enterprise network configurations |
| `scripts/` | Automation and management scripts |
| `monitoring/` | Monitoring and alerting examples |
| `integration/` | Integration with other tools |

## 🚀 Quick Start Examples

### Home Router Setup
```bash
# Copy home router example
cp examples/home-router/* /etc/zapret/

# Customize domains
echo "blocked-site.com" >> /etc/zapret/domains.txt

# Start service
/etc/init.d/zapret start
```

### Enterprise Setup
```bash
# Copy enterprise configuration
cp examples/enterprise/zapret.conf /etc/zapret/
cp examples/enterprise/domains-enterprise.txt /etc/zapret/domains.txt

# Apply enterprise firewall rules
./examples/enterprise/setup-firewall.sh
```

## 📋 Use Case Examples

### 1. Basic Home Setup
- **Scenario**: Home router with 2-4 devices
- **Configuration**: Basic setup with common domains
- **Resources**: Low memory and CPU usage

### 2. Small Office Setup  
- **Scenario**: Small office with 10-20 users
- **Configuration**: Balanced performance and resource usage
- **Resources**: Moderate memory and CPU usage

### 3. High-Performance Setup
- **Scenario**: High-bandwidth network with many users
- **Configuration**: Optimized for maximum throughput
- **Resources**: High memory and CPU usage

### 4. IoT Router Setup
- **Scenario**: Resource-constrained IoT devices
- **Configuration**: Minimal resource usage
- **Resources**: Very low memory and CPU usage

## 🛠️ Automation Examples

### Deployment Automation
```bash
# Automated deployment script
./examples/scripts/deploy-zapret.sh --config=basic --domains=social-media
```

### Monitoring Automation
```bash
# Set up automated monitoring
./examples/monitoring/setup-monitoring.sh
```

### Backup Automation
```bash
# Automated daily backups
./examples/scripts/daily-backup.sh
```

## 📊 Integration Examples

### Network Monitoring Integration
- Nagios/Zabbix monitoring
- SNMP integration
- Log aggregation

### Security Integration
- Firewall integration
- IDS/IPS integration
- SIEM integration

## 🔧 Customization

All examples can be customized for your specific needs:

1. **Copy example to your environment**
2. **Modify configuration files**  
3. **Update domain lists**
4. **Adjust firewall rules**
5. **Test and deploy**

## 📞 Support

For questions about specific examples:
- Check the README in each example directory
- Review the configuration comments
- Consult the main documentation
- Ask in GitHub Discussions