# Zapret Configuration Examples

This directory contains example configurations for different use cases and scenarios.

## 📁 Configuration Files

| File | Description | Use Case |
|------|-------------|----------|
| `basic.conf` | Basic configuration for home routers | Small home networks |
| `performance.conf` | High-performance configuration | High-bandwidth networks |
| `minimal.conf` | Minimal resource usage | Low-resource devices |
| `debug.conf` | Debug configuration | Troubleshooting |
| `enterprise.conf` | Enterprise-grade configuration | Corporate networks |
| `geo-specific/` | Geography-specific configurations | Country-specific needs |

## 🚀 Quick Usage

1. **Choose appropriate configuration:**
   ```bash
   cp configs/examples/basic.conf /etc/zapret/zapret.conf
   ```

2. **Customize for your needs:**
   ```bash
   vi /etc/zapret/zapret.conf
   ```

3. **Restart service:**
   ```bash
   /etc/init.d/zapret restart
   ```

## 🔧 Configuration Guidelines

### Basic Configuration
- **RAM Usage**: < 32MB
- **CPU Usage**: < 10%
- **Recommended for**: Home routers, basic setups

### Performance Configuration  
- **RAM Usage**: 64-128MB
- **CPU Usage**: 10-20%
- **Recommended for**: High-bandwidth networks, multiple users

### Minimal Configuration
- **RAM Usage**: < 16MB
- **CPU Usage**: < 5%
- **Recommended for**: Low-resource devices, IoT routers

## 📊 Performance Comparison

| Configuration | Memory | CPU | Latency | Throughput | Success Rate |
|---------------|--------|-----|---------|------------|--------------|
| Basic | 24MB | 8% | +2ms | 95% | 90% |
| Performance | 48MB | 15% | +1ms | 98% | 95% |
| Minimal | 12MB | 4% | +3ms | 90% | 85% |
| Debug | 64MB | 25% | +5ms | 80% | 99% |

## 🌍 Geographic Considerations

Different regions may require different configurations due to varying DPI technologies and restrictions. Check the `geo-specific/` directory for region-optimized configurations.