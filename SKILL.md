---
name: intranet-optimization
description: >
  Enterprise intranet performance optimization and diagnostics.
  Automated network analysis, DNS tuning, caching strategies, proxy configuration, 
  service discovery, security hardening, bandwidth management. Includes diagnostic
  scripts and configuration templates.
version: 1.0.0
tags: [intranet, network, optimization, devops, performance]
---

# Intranet Optimization

## Overview

This skill provides comprehensive solutions for corporate intranet environment optimization.

## Quick Start

### 1. Run Basic Network Diagnostics
```bash
intranet diagnose-basic
```

### 2. Deploy DNS Cache
```bash
intranet setup-dns-cache
```

### 3. Configure Package Cache
```bash
intranet setup-package-cache
```

### 4. Optimize Bandwidth
```bash
intranet optimize-bandwidth
```

## Core Features

1. **Network Diagnostics** - Automated network analysis and latency testing
2. **DNS Optimization** - Local DNS caching and forwarding configuration
3. **Caching Strategy** - Multi-level cache deployment (APT/Docker/NPM)
4. **Proxy Acceleration** - HTTP/HTTPS/SOCKS proxy setup
5. **High Availability** - Keepalived + HAProxy deployment
6. **Security Hardening** - Firewall, SSH, TLS configuration
7. **Bandwidth Management** - QoS and traffic shaping
8. **Monitoring System** - Continuous monitoring and alerting

## Scripts Included

- `scripts/quick-diagnose.sh` - Quick network diagnostics
- `scripts/monitor-intranet.py` - Continuous monitoring
- `scripts/setup-dns.sh` - DNS cache deployment
- `scripts/setup-proxy.sh` - Proxy configuration
- `scripts/optimize-network.sh` - Network optimization

## Templates Included

- `templates/unbound.conf` - DNS cache configuration
- `templates/haproxy.cfg` - Load balancer configuration
- `templates/apt-cache.conf` - APT cache configuration
- `templates/sqm.conf` - Bandwidth management
- `templates/keepalived.conf` - High availability

## Development & Troubleshooting

### Lessons Learned During Creation

**Python Script Syntax Issues**
- **Problem**: String literal handling across multi-line operations
- **Solution**: Use consistent newline escaping (`\n`) and verify all string literals are properly terminated
- **Testing**: Always test Python scripts with `--once` flag before deployment

**Cross-Platform Compatibility**
- **Linux vs macOS**: Commands like `hostname -I`, `free`, and `ethtool` behave differently
- **Solution**: Include fallback commands and OS detection in scripts
- **Pattern**: Check for command existence before execution: `if command -v cmd &> /dev/null`

**Function Definition Order**
- **Problem**: Python function definitions must precede their usage
- **Solution**: Define `measure_latency()` before calling it in `run_checks()`
- **Linting**: Always run basic syntax checks: `python3 -m py_compile script.py`

### Common Issues & Fixes

**Script Execution Failures**
```bash
# Check script syntax
bash -n script.sh
python3 -m py_compile script.py

# Run with debugging
bash -x script.sh
python3 -v script.py
```

**Permission Issues**
```bash
# Ensure scripts are executable
chmod +x *.sh

# Check Python shebangs
head -1 script.py  # Should be #!/usr/bin/env python3
```

**Network Tool Dependencies**
- `nc` (netcat) for connectivity testing
- `dig` for DNS resolution testing
- `ping` for latency measurement
- `iperf3` for bandwidth testing (optional)

**Template Customization Requirements**
- Replace `10.0.x.x` IP ranges with your actual subnet
- Update `company.com` domains to match your organization
- Adjust timeout values based on network latency
- Modify cache sizes according to available disk space

### Testing Checklist

Before deploying in production:
- [ ] Run `./quick-diagnose.sh` without errors
- [ ] Execute `python3 monitor-intranet.py --once` successfully
- [ ] Test each setup script with `--dry-run` if available
- [ ] Validate template syntax (HAProxy, Keepalived configs)
- [ ] Check for port conflicts (53, 3142, 8081, 5000)
- [ ] Verify backup of existing configurations
- [ ] Test rollback procedures

## Contributing

When extending this skill:
1. Test scripts on both Linux (Ubuntu/CentOS) and macOS if possible
2. Use `set -e` in bash scripts for error handling
3. Add `#!/usr/bin/env python3` shebang to Python scripts
4. Document any new dependencies in comments
5. Include usage examples for new features

## Related Skills

- devops/nous-portal-setup - DNS configuration
- productivity/mistral-ocr - Log analysis
- github/github-repo-management - Configuration management
