# 🏗️ Architecture Documentation

This document describes the architecture and design principles of the Zapret & OpenWrt setup.

## 📐 System Architecture

### High-Level Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    Internet/ISP                             │
└─────────────────────┬───────────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────────┐
│                 OpenWrt Router                              │
│  ┌─────────────┐ ┌──────────────┐ ┌─────────────────────┐   │
│  │  WAN        │ │    Zapret    │ │    LAN/WiFi         │   │
│  │ Interface   │ │   DPI Bypass │ │   Interfaces        │   │
│  └─────────────┘ └──────────────┘ └─────────────────────┘   │
└─────────────────────┬───────────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────────┐
│              Local Network Devices                         │
│  📱 Mobile    💻 Laptop    🖥️ Desktop    📺 Smart TV       │
└─────────────────────────────────────────────────────────────┘
```

### Component Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Zapret System                          │
│                                                             │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐     │
│  │   Config    │    │    Core     │    │  Firewall   │     │
│  │ Management  │◄──►│   Engine    │◄──►│   Rules     │     │
│  └─────────────┘    └─────────────┘    └─────────────┘     │
│         ▲                   ▲                   ▲          │
│         │                   │                   │          │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐     │
│  │   Domain    │    │  Packet     │    │ Monitoring  │     │
│  │   Filter    │    │ Processing  │    │ & Logging   │     │
│  └─────────────┘    └─────────────┘    └─────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

## 🔧 Core Components

### 1. Configuration Management

#### Purpose
Manages all system configuration files and settings.

#### Components
- **Main Config (`zapret.conf`)**: Core system settings
- **Domain List (`domains.txt`)**: Domains to bypass
- **Firewall Rules (`firewall.sh`)**: Network traffic rules

#### Architecture
```
Configuration Management
├── Config Parser
├── Validation Engine  
├── Template System
└── Dynamic Updates
```

### 2. Packet Processing Engine

#### Purpose
Core DPI bypass functionality that processes network packets.

#### Flow Diagram
```
Incoming Packet
      │
      ▼
┌─────────────┐
│   Netfilter │
│    Queue    │
└─────────────┘
      │
      ▼
┌─────────────┐    ┌─────────────┐
│   Domain    │───►│   Method    │
│   Matching  │    │  Selection  │
└─────────────┘    └─────────────┘
      │                   │
      ▼                   ▼
┌─────────────┐    ┌─────────────┐
│   Packet    │    │   Packet    │
│ Modification│◄───│ Processing  │
└─────────────┘    └─────────────┘
      │
      ▼
Modified Packet to Destination
```

### 3. Firewall Integration

#### Purpose
Integrates with OpenWrt's firewall system to redirect traffic.

#### Rule Structure
```
Internet Traffic
      │
      ▼
┌─────────────┐
│  iptables   │
│   Rules     │
└─────────────┘
      │
      ▼ (matching traffic)
┌─────────────┐
│  NFQUEUE    │
│ Processing  │
└─────────────┘
      │
      ▼ (modified)
Continue to Destination
```

## 🌐 Network Flow

### Traffic Processing Flow

1. **Packet Arrival**: Network packet arrives at router
2. **Firewall Check**: iptables rules evaluate packet
3. **Queue Decision**: Matching packets sent to NFQUEUE
4. **Domain Check**: Zapret checks if domain requires bypass
5. **Method Application**: Appropriate DPI bypass method applied
6. **Packet Modification**: Packet modified according to method
7. **Release**: Modified packet released to continue journey

### Detailed Network Flow

```
┌─────────────┐
│   Client    │
│   Device    │
└──────┬──────┘
       │ 1. HTTP/HTTPS Request
       ▼
┌─────────────┐
│   Router    │
│ (OpenWrt)   │
│             │
│ ┌─────────┐ │ 2. Firewall Rules Check
│ │iptables │ │
│ └─────────┘ │
└──────┬──────┘
       │ 3. NFQUEUE (if matches)
       ▼
┌─────────────┐
│   Zapret    │
│   Engine    │
│             │
│ ┌─────────┐ │ 4. Domain Check
│ │ Domain  │ │
│ │ Filter  │ │
│ └─────────┘ │
│             │
│ ┌─────────┐ │ 5. DPI Bypass
│ │ Packet  │ │
│ │Processor│ │
│ └─────────┘ │
└──────┬──────┘
       │ 6. Modified Packet
       ▼
┌─────────────┐
│  Internet/  │
│ Destination │
│   Server    │
└─────────────┘
```

## 🏛️ Software Architecture

### Modular Design

```
┌─────────────────────────────────────────────────────────────┐
│                     Application Layer                      │
├─────────────────────────────────────────────────────────────┤
│ Scripts   │ Monitor  │ Config  │ Backup  │ Update Manager │
├─────────────────────────────────────────────────────────────┤
│                    Core Engine Layer                       │
├─────────────────────────────────────────────────────────────┤
│ Domain    │ Packet   │ DPI     │ Queue   │ State Machine  │
│ Manager   │ Parser   │ Bypass  │ Manager │                │
├─────────────────────────────────────────────────────────────┤
│                  System Interface Layer                    │
├─────────────────────────────────────────────────────────────┤
│ Netfilter │ iptables │ Config  │ Logging │ Process Mgmt   │
│ Interface │ Manager  │ Parser  │ System  │                │
├─────────────────────────────────────────────────────────────┤
│                   Operating System                         │
│                      (OpenWrt)                            │
└─────────────────────────────────────────────────────────────┘
```

### Component Interactions

```
Configuration Files
        │
        ▼
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│    Init     │───►│   Service   │───►│  Firewall   │
│   Script    │    │   Daemon    │    │   Rules     │
└─────────────┘    └─────────────┘    └─────────────┘
        │                   │                   │
        ▼                   ▼                   ▼
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Config    │    │   Packet    │    │  Network    │
│ Validation  │    │ Processing  │    │ Interface   │
└─────────────┘    └─────────────┘    └─────────────┘
```

## 📦 File System Organization

### Directory Structure

```
/opt/zapret/                    # Main installation directory
├── zapret                      # Main executable
├── scripts/                    # Management scripts
│   ├── install.sh
│   ├── configure.sh
│   ├── monitor.sh
│   ├── backup.sh
│   └── update.sh
└── lib/                        # Support libraries (if any)

/etc/zapret/                    # Configuration directory
├── zapret.conf                 # Main configuration
├── domains.txt                 # Domain list
└── firewall.sh                 # Firewall rules

/var/log/                       # Log directory
├── zapret.log                  # Main log file
└── zapret-install.log          # Installation log

/etc/init.d/                    # System service
└── zapret                      # Init script

/etc/logrotate.d/               # Log rotation
└── zapret                      # Logrotate config
```

### Configuration Hierarchy

```
zapret.conf (Main Config)
├── Basic Settings
│   ├── Operation Mode
│   ├── DPI Method
│   └── Performance Settings
├── Network Settings
│   ├── Firewall Rules
│   ├── Port Configuration
│   └── Interface Binding
├── Logging Settings
│   ├── Log Level
│   ├── Log Files
│   └── Debug Options
└── Advanced Settings
    ├── Custom Options
    ├── Protocol Settings
    └── Optimization Flags
```

## 🔄 Data Flow Architecture

### Configuration Data Flow

```
User Input
    │
    ▼
┌─────────────┐
│ Interactive │
│   Config    │
└─────────────┘
    │
    ▼
┌─────────────┐    ┌─────────────┐
│ Validation  │───►│  Template   │
│   Engine    │    │  Generator  │
└─────────────┘    └─────────────┘
    │                      │
    ▼                      ▼
┌─────────────┐    ┌─────────────┐
│ Config File │    │ Firewall    │
│  Creation   │    │ Rule Gen    │
└─────────────┘    └─────────────┘
    │                      │
    ▼                      ▼
┌─────────────┐    ┌─────────────┐
│   Service   │    │  iptables   │
│  Restart    │    │ Application │
└─────────────┘    └─────────────┘
```

### Packet Processing Data Flow

```
Network Packet
    │
    ▼
┌─────────────┐
│ Netfilter   │
│   Hook      │
└─────────────┘
    │
    ▼
┌─────────────┐    No    ┌─────────────┐
│   Domain    │─────────►│   Pass      │
│   Match?    │          │  Through    │
└─────────────┘          └─────────────┘
    │ Yes
    ▼
┌─────────────┐
│   Method    │
│ Selection   │
└─────────────┘
    │
    ▼
┌─────────────┐
│   Packet    │
│Modification │
└─────────────┘
    │
    ▼
┌─────────────┐
│  Continue   │
│  Routing    │
└─────────────┘
```

## 🔐 Security Architecture

### Security Layers

```
┌─────────────────────────────────────────────────────────────┐
│                 Application Security                       │
├─────────────────────────────────────────────────────────────┤
│ • Input Validation                                         │
│ • Configuration Protection                                 │
│ • Secure Defaults                                          │
├─────────────────────────────────────────────────────────────┤
│                  Network Security                          │
├─────────────────────────────────────────────────────────────┤
│ • Firewall Rules                                           │
│ • Traffic Filtering                                        │
│ • Rate Limiting                                            │
├─────────────────────────────────────────────────────────────┤
│                  System Security                           │
├─────────────────────────────────────────────────────────────┤
│ • File Permissions                                         │
│ • Process Isolation                                        │
│ • Log Security                                             │
├─────────────────────────────────────────────────────────────┤
│                Infrastructure Security                     │
├─────────────────────────────────────────────────────────────┤
│ • SSH Hardening                                            │
│ • Access Control                                           │
│ • Update Management                                        │
└─────────────────────────────────────────────────────────────┘
```

### Trust Boundaries

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Untrusted │    │   Router    │    │   Trusted   │
│   Internet  │◄──►│ (Zapret)    │◄──►│ Local Net   │
└─────────────┘    └─────────────┘    └─────────────┘
                           │
                           ▼
                   ┌─────────────┐
                   │   Config    │
                   │ Management  │
                   └─────────────┘
```

## ⚡ Performance Architecture

### Multi-Threading Model

```
Main Process
    │
    ├── Configuration Thread
    │   ├── Config Monitoring
    │   └── Dynamic Updates
    │
    ├── Packet Processing Threads (1-N)
    │   ├── Thread 1: Queue 200
    │   ├── Thread 2: Queue 201
    │   └── Thread N: Queue 200+N
    │
    ├── Monitoring Thread
    │   ├── Performance Metrics
    │   ├── Health Checks
    │   └── Log Management
    │
    └── Control Thread
        ├── Signal Handling
        ├── Graceful Shutdown
        └── Error Recovery
```

### Memory Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Memory Layout                           │
├─────────────────────────────────────────────────────────────┤
│ Text Segment        │ Executable Code                      │
├─────────────────────────────────────────────────────────────┤
│ Data Segment        │ Global Variables                     │
├─────────────────────────────────────────────────────────────┤
│ Heap                │ Dynamic Allocations                  │
│                     │ • Packet Buffers                    │
│                     │ • Configuration Data                │
│                     │ • Domain Lists                      │
├─────────────────────────────────────────────────────────────┤
│ Stack               │ Thread Stacks                       │
│                     │ • Main Thread                       │
│                     │ • Worker Threads                    │
│                     │ • Monitoring Thread                 │
└─────────────────────────────────────────────────────────────┘
```

## 🔧 Deployment Architecture

### Installation Process

```
Download & Extract
    │
    ▼
┌─────────────┐
│   System    │
│   Check     │
└─────────────┘
    │
    ▼
┌─────────────┐
│ Dependency  │
│  Install    │
└─────────────┘
    │
    ▼
┌─────────────┐
│   Binary    │
│ Installation│
└─────────────┘
    │
    ▼
┌─────────────┐
│ Configuration│
│   Creation  │
└─────────────┘
    │
    ▼
┌─────────────┐
│   Service   │
│ Integration │
└─────────────┘
```

### Service Management

```
OpenWrt Init System
    │
    ▼
┌─────────────┐
│ procd init  │
│   script    │
└─────────────┘
    │
    ▼
┌─────────────┐    ┌─────────────┐
│   Service   │───►│  Firewall   │
│    Start    │    │Rules Apply  │
└─────────────┘    └─────────────┘
    │                      │
    ▼                      ▼
┌─────────────┐    ┌─────────────┐
│   Health    │    │   Packet    │
│ Monitoring  │    │ Processing  │
└─────────────┘    └─────────────┘
```

## 📊 Monitoring Architecture

### Metrics Collection

```
┌─────────────────────────────────────────────────────────────┐
│                  Monitoring System                         │
├─────────────────────────────────────────────────────────────┤
│ System Metrics      │ Application Metrics                  │
├─────────────────────────────────────────────────────────────┤
│ • CPU Usage         │ • Packet Processing Rate             │
│ • Memory Usage      │ • Queue Lengths                      │
│ • Network I/O       │ • Bypass Success Rate                │
│ • Disk Usage        │ • Error Rates                        │
├─────────────────────────────────────────────────────────────┤
│ Custom Metrics      │ External Metrics                     │
├─────────────────────────────────────────────────────────────┤
│ • Domain Hit Rate   │ • Network Latency                    │
│ • Method Efficiency │ • Bandwidth Utilization              │
│ • Configuration     │ • External Service Health            │
│   Changes           │                                      │
└─────────────────────────────────────────────────────────────┘
```

### Alerting System

```
Metric Collection
    │
    ▼
┌─────────────┐
│ Threshold   │
│  Checking   │
└─────────────┘
    │
    ▼
┌─────────────┐
│   Alert     │
│ Generation  │
└─────────────┘
    │
    ▼
┌─────────────┐    ┌─────────────┐
│   Local     │    │   Remote    │
│   Actions   │    │   Notify    │
└─────────────┘    └─────────────┘
```

## 🔄 Update Architecture

### Update Process Flow

```
Update Check
    │
    ▼
┌─────────────┐
│   Version   │
│ Comparison  │
└─────────────┘
    │
    ▼
┌─────────────┐
│   Backup    │
│  Creation   │
└─────────────┘
    │
    ▼
┌─────────────┐
│  Download   │
│ New Version │
└─────────────┘
    │
    ▼
┌─────────────┐    Success    ┌─────────────┐
│   Install   │──────────────►│  Complete   │
│   Update    │               │             │
└─────────────┘               └─────────────┘
    │ Failure
    ▼
┌─────────────┐
│  Rollback   │
│   Process   │
└─────────────┘
```

## 🎯 Design Principles

### Core Principles

1. **Simplicity**: Easy to install and configure
2. **Reliability**: Stable operation under various conditions
3. **Performance**: Minimal impact on network performance
4. **Security**: Secure by default configuration
5. **Maintainability**: Easy to update and troubleshoot
6. **Portability**: Works across different OpenWrt versions
7. **Modularity**: Components can be updated independently

### Architectural Patterns

- **Layered Architecture**: Clear separation of concerns
- **Plugin Architecture**: Extensible DPI bypass methods
- **Configuration-Driven**: Behavior controlled by configuration
- **Event-Driven**: Reactive to network traffic and system events
- **Fail-Safe**: Graceful degradation when components fail

---

This architecture supports a robust, scalable, and maintainable system for DPI bypass on OpenWrt routers while maintaining security and performance standards.