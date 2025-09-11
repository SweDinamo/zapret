# Home Router Setup Example

This example shows how to set up Zapret on a typical home router.

## 📋 Requirements

- OpenWrt 21.02+ router
- 64MB+ RAM
- 16MB+ storage
- Internet connection

## 🚀 Quick Setup

```bash
# Copy configuration
cp examples/home-router/zapret.conf /etc/zapret/
cp examples/home-router/domains.txt /etc/zapret/
cp examples/home-router/firewall.sh /etc/zapret/

# Make firewall script executable
chmod +x /etc/zapret/firewall.sh

# Start service
/etc/init.d/zapret enable
/etc/init.d/zapret start
```

## ⚙️ Configuration Details

### Router Specifications
- **Model**: TP-Link Archer C7 (example)
- **CPU**: Dual-core ARM
- **RAM**: 128MB
- **Flash**: 16MB

### Network Setup
- **WAN**: PPPoE connection to ISP
- **LAN**: 192.168.1.0/24 network
- **WiFi**: 2.4GHz and 5GHz bands
- **Devices**: 2-4 family devices

### Performance Expectations
- **Latency Impact**: +2-3ms
- **Throughput Impact**: 3-5% reduction
- **CPU Usage**: 5-8%
- **Memory Usage**: ~20MB

## 📝 Domain List

The included domain list covers common social media and streaming sites:

```
# Social Media
facebook.com
instagram.com
twitter.com
youtube.com

# Streaming
netflix.com
hulu.com
twitch.tv

# News
bbc.com
cnn.com
reddit.com
```

## 🔧 Customization

### Adding Personal Domains
```bash
echo "my-blocked-site.com" >> /etc/zapret/domains.txt
/etc/init.d/zapret restart
```

### Performance Tuning
```bash
# For older/slower routers, reduce fragment size
sed -i 's/FRAGMENT_SIZE=40/FRAGMENT_SIZE=32/' /etc/zapret/zapret.conf

# For newer routers, you can increase threads
sed -i 's/THREADS=1/THREADS=2/' /etc/zapret/zapret.conf
```

## 📊 Monitoring

### Check Status
```bash
./scripts/monitor.sh --status
```

### View Logs
```bash
./scripts/monitor.sh --logs 20
```

### Performance Check
```bash
# Before/after speed test
wget -O /dev/null http://speedtest.tele2.net/10MB.zip
```

## 🛠️ Troubleshooting

### Common Issues

1. **Service won't start**
   ```bash
   # Check logs
   tail /var/log/zapret.log
   
   # Verify configuration
   cat /etc/zapret/zapret.conf
   ```

2. **No bypass effect**
   ```bash
   # Check firewall rules
   iptables -L -n | grep NFQUEUE
   
   # Verify domains
   cat /etc/zapret/domains.txt
   ```

3. **Slow performance**
   ```bash
   # Reduce threads
   sed -i 's/THREADS=2/THREADS=1/' /etc/zapret/zapret.conf
   /etc/init.d/zapret restart
   ```

## 📞 Support

This is a basic home setup. For more advanced configurations, check:
- [Configuration Guide](../../docs/configuration.md)
- [Troubleshooting Guide](../../docs/troubleshooting.md)
- [Performance Guide](../../docs/performance.md)