# ⚡ Performance Optimization Guide

This guide helps you optimize Zapret performance for your specific hardware and network requirements.

## 📊 Performance Metrics

### Key Performance Indicators

| Metric | Target | Measurement |
|--------|--------|-------------|
| **Latency Impact** | < 5ms | `ping` tests before/after |
| **Throughput Impact** | < 10% | Speed tests |
| **CPU Usage** | < 20% | `top` command |
| **Memory Usage** | < 64MB | `free -m` |
| **Success Rate** | > 90% | Bypass effectiveness |

### Benchmarking

#### Before/After Testing
```bash
# Before Zapret installation
ping -c 10 8.8.8.8
wget -O /dev/null http://speedtest.tele2.net/100MB.zip

# Install and configure Zapret
./scripts/install.sh
./scripts/configure.sh

# After Zapret installation  
ping -c 10 8.8.8.8
wget -O /dev/null http://speedtest.tele2.net/100MB.zip
```

#### Performance Monitoring
```bash
# Use built-in monitoring
./scripts/monitor.sh --performance

# Real-time monitoring
./scripts/monitor.sh --watch
```

## 🔧 Hardware Optimization

### Router Specifications Impact

#### Low-End Routers (32MB RAM, Single Core)
```bash
# Minimal configuration
THREADS=1
FRAGMENT_SIZE=32
QUEUE_LEN=64
LOW_MEMORY_MODE=1
LOG_LEVEL=error
```

#### Mid-Range Routers (64-128MB RAM, Dual Core)
```bash
# Balanced configuration
THREADS=2
FRAGMENT_SIZE=40
QUEUE_LEN=1024
LOW_MEMORY_MODE=0
LOG_LEVEL=info
```

#### High-End Routers (256MB+ RAM, Quad Core)
```bash
# Performance configuration
THREADS=4
FRAGMENT_SIZE=64
QUEUE_LEN=4096
LOW_MEMORY_MODE=0
LOG_LEVEL=warning
```

### CPU Optimization

#### Thread Configuration
```bash
# Single-core optimization
THREADS=1
CPU_AFFINITY="0"

# Multi-core optimization
THREADS=$(nproc)
CPU_AFFINITY="0,1,2,3"

# Hybrid approach (reserve cores for system)
THREADS=$(($(nproc) - 1))
```

#### CPU Frequency Scaling
```bash
# Set performance governor
echo performance > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor

# Check current frequency
cat /proc/cpuinfo | grep "cpu MHz"
```

### Memory Optimization

#### Memory Usage Reduction
```bash
# Enable low memory mode
LOW_MEMORY_MODE=1

# Reduce queue sizes
QUEUE_LEN=64

# Disable unnecessary features
DEBUG_MODE=0
STATISTICS=0
EXTENDED_LOGGING=0
```

#### Memory Monitoring
```bash
# Monitor memory usage
watch 'free -m'

# Check memory leaks
ps aux | grep zapret | awk '{print $6}'  # RSS memory

# Memory optimization script
#!/bin/bash
MEMORY_THRESHOLD=80  # Percentage
CURRENT_MEMORY=$(free | grep Mem | awk '{printf("%.0f", $3/$2 * 100.0)}')
if [ "$CURRENT_MEMORY" -gt "$MEMORY_THRESHOLD" ]; then
    echo "High memory usage detected: ${CURRENT_MEMORY}%"
    /etc/init.d/zapret restart
fi
```

## 🌐 Network Optimization

### Fragment Size Optimization

#### Determining Optimal Fragment Size
```bash
# Test different fragment sizes
for size in 32 40 48 56 64; do
    echo "Testing fragment size: $size"
    sed -i "s/FRAGMENT_SIZE=.*/FRAGMENT_SIZE=$size/" /etc/zapret/zapret.conf
    /etc/init.d/zapret restart
    sleep 5
    
    # Test performance
    curl -o /dev/null -s -w "%{time_total}\n" https://example.com
done
```

#### Fragment Size Guidelines

| Network Type | Fragment Size | Reason |
|--------------|---------------|---------|
| **DSL/Cable** | 40-48 | Standard MTU compatibility |
| **Fiber** | 56-64 | Higher MTU tolerance |
| **Mobile** | 32-40 | Variable MTU sizes |
| **Satellite** | 32 | High latency, small packets |

### Queue Optimization

#### Queue Length Tuning
```bash
# Low bandwidth (< 10Mbps)
QUEUE_LEN=64

# Medium bandwidth (10-100Mbps)
QUEUE_LEN=1024

# High bandwidth (> 100Mbps)
QUEUE_LEN=4096

# Dynamic queue sizing
BANDWIDTH=$(cat /sys/class/net/$(ip route | awk '/default/ {print $5}')/speed 2>/dev/null || echo 100)
QUEUE_LEN=$((BANDWIDTH * 10))
```

#### NFQUEUE Optimization
```bash
# Multiple NFQUEUE instances for load distribution
NFQUEUE_NUM_BASE=200
for i in $(seq 0 $((THREADS-1))); do
    NFQUEUE_NUM=$((NFQUEUE_NUM_BASE + i))
    iptables -A FORWARD -p tcp --dport 443 -m statistic --mode nth --every $THREADS --packet $i -j NFQUEUE --queue-num $NFQUEUE_NUM
done
```

### Connection Optimization

#### Connection Tracking
```bash
# Optimize connection tracking
echo 65536 > /proc/sys/net/netfilter/nf_conntrack_max
echo 300 > /proc/sys/net/netfilter/nf_conntrack_tcp_timeout_established

# For high-connection scenarios
echo 131072 > /proc/sys/net/netfilter/nf_conntrack_max
```

#### TCP Optimization
```bash
# TCP window scaling
echo 1 > /proc/sys/net/ipv4/tcp_window_scaling

# TCP congestion control
echo bbr > /proc/sys/net/ipv4/tcp_congestion_control

# Buffer sizes
echo "4096 87380 6291456" > /proc/sys/net/ipv4/tcp_rmem
echo "4096 65536 4194304" > /proc/sys/net/ipv4/tcp_wmem
```

## ⚙️ Configuration Optimization

### DPI Bypass Method Selection

#### Performance Comparison

| Method | CPU Usage | Memory | Latency | Success Rate |
|--------|-----------|--------|---------|--------------|
| **fake** | Low | Low | +1ms | 85% |
| **split** | Medium | Medium | +2ms | 95% |
| **disorder** | Medium | Low | +3ms | 90% |
| **ipfrag** | High | Low | +2ms | 95% |

#### Method Selection Logic
```bash
# Auto-select based on system resources
TOTAL_RAM=$(free -m | awk '/^Mem:/{print $2}')
CPU_CORES=$(nproc)

if [ "$TOTAL_RAM" -lt 64 ]; then
    DESYNC_METHOD="fake"
elif [ "$TOTAL_RAM" -lt 128 ]; then
    DESYNC_METHOD="split"
else
    DESYNC_METHOD="split,fake"
fi
```

### Protocol-Specific Optimization

#### HTTPS vs HTTP Processing
```bash
# HTTPS only (most common)
ENABLE_HTTPS=1
ENABLE_HTTP=0

# Different settings for different protocols
if [ "$PROTOCOL" = "https" ]; then
    FRAGMENT_SIZE=64
    DESYNC_METHOD="split"
else
    FRAGMENT_SIZE=40
    DESYNC_METHOD="fake"
fi
```

#### Port-Specific Rules
```bash
# Optimize for common ports
iptables -A FORWARD -p tcp --dport 443 -j NFQUEUE --queue-num 200  # HTTPS
iptables -A FORWARD -p tcp --dport 80 -j NFQUEUE --queue-num 201   # HTTP
iptables -A FORWARD -p tcp --dport 8080 -j NFQUEUE --queue-num 202 # Alt HTTP
```

## 📈 Performance Monitoring

### Real-Time Monitoring

#### System Monitoring Script
```bash
#!/bin/bash
# performance-monitor.sh

while true; do
    clear
    echo "=== Zapret Performance Monitor ==="
    echo "Time: $(date)"
    echo ""
    
    # CPU Usage
    CPU_USAGE=$(top -bn1 | grep "zapret" | awk '{print $9}')
    echo "CPU Usage: ${CPU_USAGE}%"
    
    # Memory Usage
    MEM_USAGE=$(ps aux | grep zapret | grep -v grep | awk '{print $6}')
    echo "Memory Usage: ${MEM_USAGE}KB"
    
    # Network Stats
    RX_BYTES=$(cat /sys/class/net/$(ip route | awk '/default/ {print $5}')/statistics/rx_bytes)
    TX_BYTES=$(cat /sys/class/net/$(ip route | awk '/default/ {print $5}')/statistics/tx_bytes)
    echo "Network RX: $((RX_BYTES/1024/1024))MB"
    echo "Network TX: $((TX_BYTES/1024/1024))MB"
    
    # Queue Stats
    QUEUE_STATS=$(iptables -L -v -n | grep NFQUEUE)
    echo "Queue Stats: $QUEUE_STATS"
    
    sleep 5
done
```

#### Performance Logging
```bash
#!/bin/bash
# Log performance metrics

LOG_FILE="/var/log/zapret-performance.log"

log_performance() {
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    local cpu_usage=$(top -bn1 | grep zapret | awk '{print $9}' | head -1)
    local mem_usage=$(ps aux | grep zapret | grep -v grep | awk '{print $6}' | head -1)
    local load_avg=$(cat /proc/loadavg | cut -d' ' -f1)
    
    echo "$timestamp,CPU:$cpu_usage,MEM:$mem_usage,LOAD:$load_avg" >> "$LOG_FILE"
}

# Run every minute
while true; do
    log_performance
    sleep 60
done
```

### Performance Analysis

#### Bottleneck Identification
```bash
#!/bin/bash
# Identify performance bottlenecks

echo "=== Performance Analysis ==="

# CPU bottleneck check
CPU_USAGE=$(top -bn1 | grep zapret | awk '{print $9}' | head -1)
if [ "${CPU_USAGE%.*}" -gt 80 ]; then
    echo "WARNING: High CPU usage - consider reducing threads or fragment size"
fi

# Memory bottleneck check
MEM_USAGE=$(ps aux | grep zapret | grep -v grep | awk '{print $6}' | head -1)
if [ "$MEM_USAGE" -gt 50000 ]; then
    echo "WARNING: High memory usage - enable low memory mode"
fi

# Network bottleneck check
DROPPED_PACKETS=$(iptables -L -v -n | grep NFQUEUE | awk '{print $2}')
if [ "$DROPPED_PACKETS" -gt 100 ]; then
    echo "WARNING: Packets being dropped - increase queue size"
fi
```

## 🔄 Dynamic Optimization

### Auto-Tuning Script
```bash
#!/bin/bash
# Auto-tune Zapret based on system conditions

CONFIG_FILE="/etc/zapret/zapret.conf"

# Measure current performance
CPU_CORES=$(nproc)
TOTAL_RAM=$(free -m | awk '/^Mem:/{print $2}')
BANDWIDTH=$(cat /sys/class/net/$(ip route | awk '/default/ {print $5}')/speed 2>/dev/null || echo 100)

# Auto-tune threads
if [ "$CPU_CORES" -eq 1 ]; then
    OPTIMAL_THREADS=1
elif [ "$CPU_CORES" -eq 2 ]; then
    OPTIMAL_THREADS=2
else
    OPTIMAL_THREADS=$((CPU_CORES - 1))  # Reserve one core
fi

# Auto-tune memory settings
if [ "$TOTAL_RAM" -lt 64 ]; then
    OPTIMAL_QUEUE_LEN=64
    LOW_MEMORY=1
elif [ "$TOTAL_RAM" -lt 128 ]; then
    OPTIMAL_QUEUE_LEN=1024
    LOW_MEMORY=0
else
    OPTIMAL_QUEUE_LEN=4096
    LOW_MEMORY=0
fi

# Auto-tune fragment size based on bandwidth
if [ "$BANDWIDTH" -lt 50 ]; then
    OPTIMAL_FRAGMENT=32
elif [ "$BANDWIDTH" -lt 100 ]; then
    OPTIMAL_FRAGMENT=40
else
    OPTIMAL_FRAGMENT=64
fi

# Apply optimizations
sed -i "s/THREADS=.*/THREADS=$OPTIMAL_THREADS/" "$CONFIG_FILE"
sed -i "s/QUEUE_LEN=.*/QUEUE_LEN=$OPTIMAL_QUEUE_LEN/" "$CONFIG_FILE"
sed -i "s/FRAGMENT_SIZE=.*/FRAGMENT_SIZE=$OPTIMAL_FRAGMENT/" "$CONFIG_FILE"
sed -i "s/LOW_MEMORY_MODE=.*/LOW_MEMORY_MODE=$LOW_MEMORY/" "$CONFIG_FILE"

echo "Auto-tuning completed:"
echo "  Threads: $OPTIMAL_THREADS"
echo "  Queue Length: $OPTIMAL_QUEUE_LEN"
echo "  Fragment Size: $OPTIMAL_FRAGMENT"
echo "  Low Memory Mode: $LOW_MEMORY"

# Restart service
/etc/init.d/zapret restart
```

### Load-Based Scaling
```bash
#!/bin/bash
# Scale performance based on system load

while true; do
    LOAD_AVG=$(cat /proc/loadavg | cut -d' ' -f1)
    LOAD_INT=${LOAD_AVG%.*}
    
    if [ "$LOAD_INT" -gt 2 ]; then
        # High load - reduce performance impact
        sed -i 's/THREADS=.*/THREADS=1/' /etc/zapret/zapret.conf
        sed -i 's/QUEUE_LEN=.*/QUEUE_LEN=64/' /etc/zapret/zapret.conf
        /etc/init.d/zapret restart
        echo "Reduced performance due to high load: $LOAD_AVG"
    elif [ "$LOAD_INT" -lt 1 ]; then
        # Low load - increase performance
        sed -i 's/THREADS=.*/THREADS=2/' /etc/zapret/zapret.conf
        sed -i 's/QUEUE_LEN=.*/QUEUE_LEN=1024/' /etc/zapret/zapret.conf
        /etc/init.d/zapret restart
        echo "Increased performance due to low load: $LOAD_AVG"
    fi
    
    sleep 300  # Check every 5 minutes
done
```

## 📊 Performance Testing

### Comprehensive Performance Test
```bash
#!/bin/bash
# Comprehensive performance test suite

RESULTS_FILE="/tmp/zapret-performance-results.txt"

echo "=== Zapret Performance Test ===" > "$RESULTS_FILE"
echo "Date: $(date)" >> "$RESULTS_FILE"
echo "" >> "$RESULTS_FILE"

# System information
echo "=== System Information ===" >> "$RESULTS_FILE"
uname -a >> "$RESULTS_FILE"
cat /proc/cpuinfo | grep "model name" | head -1 >> "$RESULTS_FILE"
free -m >> "$RESULTS_FILE"
echo "" >> "$RESULTS_FILE"

# Before zapret
echo "=== Before Zapret ===" >> "$RESULTS_FILE"
/etc/init.d/zapret stop
sleep 5

# Latency test
echo "Latency test:" >> "$RESULTS_FILE"
ping -c 10 8.8.8.8 | tail -1 >> "$RESULTS_FILE"

# Bandwidth test
echo "Bandwidth test:" >> "$RESULTS_FILE"
wget -O /dev/null http://speedtest.tele2.net/10MB.zip 2>&1 | grep -E "saved|/s" >> "$RESULTS_FILE"

# After zapret
echo "" >> "$RESULTS_FILE"
echo "=== After Zapret ===" >> "$RESULTS_FILE"
/etc/init.d/zapret start
sleep 10

# Latency test
echo "Latency test:" >> "$RESULTS_FILE"
ping -c 10 8.8.8.8 | tail -1 >> "$RESULTS_FILE"

# Bandwidth test
echo "Bandwidth test:" >> "$RESULTS_FILE"
wget -O /dev/null http://speedtest.tele2.net/10MB.zip 2>&1 | grep -E "saved|/s" >> "$RESULTS_FILE"

# Resource usage
echo "" >> "$RESULTS_FILE"
echo "=== Resource Usage ===" >> "$RESULTS_FILE"
ps aux | grep zapret | grep -v grep >> "$RESULTS_FILE"
top -bn1 | grep zapret >> "$RESULTS_FILE"

echo "Performance test completed. Results saved to $RESULTS_FILE"
```

## 🎯 Performance Best Practices

### General Guidelines

1. **Start Conservative**: Begin with conservative settings
2. **Monitor Continuously**: Watch system resources
3. **Test Incrementally**: Make small changes and test
4. **Document Changes**: Keep track of what works
5. **Regular Maintenance**: Periodic performance reviews

### Optimization Checklist

- [ ] Determine hardware capabilities
- [ ] Choose appropriate configuration template
- [ ] Optimize thread count for CPU cores
- [ ] Tune fragment size for network
- [ ] Configure appropriate queue lengths
- [ ] Enable low memory mode if needed
- [ ] Set up performance monitoring
- [ ] Create auto-tuning scripts
- [ ] Document optimal settings
- [ ] Schedule regular performance reviews

---

**Remember**: Performance optimization is an iterative process. Start with basic settings and gradually optimize based on your specific hardware and network conditions.