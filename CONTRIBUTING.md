# 🤝 Contributing to Zapret & OpenWrt Setup

Thank you for your interest in contributing! This guide will help you get started with contributing to this project.

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Types of Contributions](#types-of-contributions)
- [Development Setup](#development-setup)
- [Contribution Workflow](#contribution-workflow)
- [Coding Standards](#coding-standards)
- [Testing Guidelines](#testing-guidelines)
- [Documentation Guidelines](#documentation-guidelines)
- [Submitting Changes](#submitting-changes)

## 🌟 Code of Conduct

This project follows a simple code of conduct:

- **Be respectful**: Treat everyone with respect and kindness
- **Be constructive**: Provide helpful feedback and suggestions
- **Be collaborative**: Work together towards common goals
- **Be inclusive**: Welcome contributors from all backgrounds
- **Be professional**: Maintain professional communication

## 🚀 Getting Started

### Prerequisites

- Basic knowledge of Linux/OpenWrt
- Understanding of networking concepts
- Familiarity with shell scripting
- Git and GitHub knowledge

### First Steps

1. **Fork the repository**
2. **Clone your fork**:
   ```bash
   git clone https://github.com/YOUR_USERNAME/zapret.git
   cd zapret
   ```
3. **Add upstream remote**:
   ```bash
   git remote add upstream https://github.com/SweDinamo/zapret.git
   ```

## 🛠️ Types of Contributions

We welcome various types of contributions:

### 📝 Documentation
- Improve existing documentation
- Add new guides and tutorials
- Translate documentation
- Fix typos and grammar

### 🐛 Bug Reports
- Report issues with clear reproduction steps
- Include system information and logs
- Suggest possible solutions

### ✨ Feature Requests
- Propose new features with detailed descriptions
- Explain use cases and benefits
- Consider implementation complexity

### 💻 Code Contributions
- Fix bugs and issues
- Implement new features
- Improve performance
- Add test coverage

### 🧪 Testing
- Test on different router models
- Validate configurations
- Performance testing
- Security testing

### 📦 Configuration Examples
- Add new configuration templates
- Share working setups
- Document specific use cases

## 🔧 Development Setup

### Setting Up Development Environment

1. **Install required tools**:
   ```bash
   # On Ubuntu/Debian
   sudo apt update
   sudo apt install git vim shellcheck
   
   # On OpenWrt
   opkg update
   opkg install git vim
   ```

2. **Clone and setup**:
   ```bash
   git clone https://github.com/YOUR_USERNAME/zapret.git
   cd zapret
   chmod +x scripts/*.sh
   ```

3. **Test environment**:
   ```bash
   # Run syntax checks
   shellcheck scripts/*.sh
   
   # Test scripts (dry run)
   ./scripts/install.sh --help
   ```

### Development Tools

- **Editor**: vim, nano, or your preferred editor
- **Linting**: shellcheck for shell scripts
- **Testing**: OpenWrt testing environment
- **Version Control**: Git

## 🔄 Contribution Workflow

### Branch Naming Convention

Use descriptive branch names:
- `feature/add-performance-monitoring`
- `bugfix/fix-memory-leak`
- `docs/update-installation-guide`
- `config/add-enterprise-example`

### Development Process

1. **Create feature branch**:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make changes**:
   - Follow coding standards
   - Add appropriate documentation
   - Test your changes

3. **Commit changes**:
   ```bash
   git add .
   git commit -m "Add: descriptive commit message"
   ```

4. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```

5. **Create Pull Request**

## 📝 Coding Standards

### Shell Scripts

#### Style Guidelines
```bash
#!/bin/bash

# Use strict error handling
set -e

# Use meaningful variable names
CONFIG_FILE="/etc/zapret/zapret.conf"
LOG_FILE="/var/log/zapret.log"

# Function naming: use snake_case
check_system_requirements() {
    # Function implementation
}

# Use proper quoting
if [ -f "$CONFIG_FILE" ]; then
    echo "Configuration file found"
fi

# Use local variables in functions
function process_config() {
    local config_file="$1"
    local temp_file="/tmp/config.tmp"
    
    # Process configuration
}
```

#### Error Handling
```bash
# Always handle errors
if ! command -v zapret >/dev/null 2>&1; then
    echo "Error: zapret not found" >&2
    exit 1
fi

# Use meaningful error messages
error() {
    echo "ERROR: $1" >&2
    exit 1
}

# Validate input parameters
if [ $# -lt 1 ]; then
    error "Usage: $0 <config_file>"
fi
```

### Configuration Files

#### Format Guidelines
```bash
# Group related settings
# Network Configuration
INTERFACE=br-lan
BRIDGE_IP=192.168.1.1

# DPI Bypass Settings
DESYNC_METHOD=fake
FRAGMENT_SIZE=40

# Use meaningful names and comments
# Fragment size in bytes (20-1500)
FRAGMENT_SIZE=40

# Number of worker threads (1-4)
THREADS=1
```

### Documentation

#### Markdown Guidelines
- Use clear, descriptive headings
- Include code examples
- Add cross-references
- Use consistent formatting

#### Comment Guidelines
```bash
# Brief description of what the function does
# Parameters:
#   $1 - configuration file path
#   $2 - optional: backup directory
# Returns:
#   0 - success
#   1 - error
function backup_config() {
    local config_file="$1"
    local backup_dir="${2:-/tmp/backup}"
    
    # Implementation details
}
```

## 🧪 Testing Guidelines

### Testing Your Changes

#### Manual Testing
1. **Test on clean OpenWrt installation**
2. **Test different router models if possible**
3. **Test various configuration scenarios**
4. **Verify backward compatibility**

#### Test Checklist
- [ ] Installation script works correctly
- [ ] Configuration script functions properly  
- [ ] Service starts and stops correctly
- [ ] Firewall rules apply correctly
- [ ] Monitoring scripts work
- [ ] Backup/restore functions work
- [ ] Documentation is accurate

#### Testing Script Example
```bash
#!/bin/bash
# Simple test script

echo "Running Zapret tests..."

# Test installation
if ./scripts/install.sh --test; then
    echo "✅ Installation test passed"
else
    echo "❌ Installation test failed"
    exit 1
fi

# Test configuration
if ./scripts/configure.sh --validate; then
    echo "✅ Configuration test passed"
else
    echo "❌ Configuration test failed"
    exit 1
fi

echo "All tests passed!"
```

### Performance Testing

Test performance impact:
```bash
# Before changes
./scripts/monitor.sh --performance > before.txt

# After changes  
./scripts/monitor.sh --performance > after.txt

# Compare results
diff before.txt after.txt
```

## 📖 Documentation Guidelines

### Documentation Structure

- **Clear headings**: Use consistent heading structure
- **Code examples**: Include working examples
- **Screenshots**: Add screenshots for UI changes
- **Cross-references**: Link to related documentation

### Writing Style

- **Be concise**: Use clear, direct language
- **Be specific**: Provide exact commands and steps
- **Be helpful**: Anticipate user questions
- **Be accurate**: Verify all information

### Documentation Checklist

- [ ] Information is accurate and up-to-date
- [ ] Code examples work correctly
- [ ] Links are functional
- [ ] Grammar and spelling are correct
- [ ] Formatting is consistent

## 📤 Submitting Changes

### Pull Request Guidelines

#### PR Title Format
- `Add: New feature description`
- `Fix: Bug description`
- `Update: Documentation/configuration update`
- `Refactor: Code improvement description`

#### PR Description Template
```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Configuration update
- [ ] Performance improvement

## Testing
- [ ] Tested on OpenWrt
- [ ] Configuration validated
- [ ] Documentation updated
- [ ] No breaking changes

## Screenshots (if applicable)
Add screenshots here

## Additional Notes
Any additional information
```

### Review Process

1. **Automated checks**: Code style, basic tests
2. **Manual review**: Functionality, documentation
3. **Testing**: Community testing on various systems
4. **Approval**: Maintainer approval
5. **Merge**: Integration into main branch

### After Submission

- **Respond to feedback**: Address review comments
- **Update PR**: Make requested changes
- **Be patient**: Reviews take time
- **Stay engaged**: Participate in discussions

## 🏆 Recognition

Contributors are recognized in several ways:

- **Contributors file**: Listed in CONTRIBUTORS.md
- **Release notes**: Mentioned in release changelog
- **GitHub**: GitHub contribution history
- **Community**: Recognition in discussions

## 📞 Getting Help

If you need help with contributing:

### Resources
- **Documentation**: Check existing docs first
- **Issues**: Search existing issues
- **Discussions**: GitHub Discussions for questions
- **Community**: Chat with other contributors

### Asking Questions

When asking for help:
1. **Search first**: Check if question was already answered
2. **Be specific**: Provide details about your issue
3. **Share context**: Include relevant information
4. **Be patient**: Wait for community response

### Communication Channels

- **GitHub Issues**: Bug reports and feature requests
- **GitHub Discussions**: General questions and discussions
- **Pull Requests**: Code review and feedback
- **Email**: Direct contact for sensitive issues

## 🙏 Thank You

Every contribution matters, no matter how small! Whether you're:
- Fixing a typo in documentation
- Reporting a bug
- Adding a new feature
- Helping other users
- Testing configurations

Your contribution helps make this project better for everyone.

---

**Happy Contributing!** 🚀