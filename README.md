# Intranet Optimization Scripts

## Quick Start

### Run Diagnostics
```bash
# Quick network diagnostics
./scripts/quick-diagnose.sh

# Continuous monitoring
./scripts/monitor-intranet.py

# Monitor once
./scripts/monitor-intranet.py --once
```

### Deploy Optimizations

```bash
# Setup DNS cache (root required)
sudo ./scripts/setup-dns.sh

# Setup package cache (root required)
sudo ./scripts/setup-cache.sh

# Optimize network parameters (root required)
sudo ./scripts/optimize-network.sh
```

## Templates

All configuration templates are in the `templates/` directory:

- `unbound.conf` - DNS cache configuration
- `haproxy.cfg` - Load balancer configuration  
- `apt-cache.conf` - APT cache configuration
- `keepalived.conf` - High availability configuration
- `sqm.conf` - Bandwidth management configuration

## Usage Examples

### 1. Deploy DNS Cache

```bash
# Copy template
cp templates/unbound.conf /etc/unbound/unbound.conf.d/

# Apply settings
sudo systemctl restart unbound

# Test DNS resolution
dig internal.company.com @127.0.0.1
```

### 2. Configure Git Proxy

```bash
# Set HTTP proxy
git config --global http.proxy http://proxy.internal:8080
git config --global https.proxy http://proxy.internal:8080

# For specific domains
git config --global http.https://github.com.proxy http://proxy.internal:8080
```

### 3. Configure APT to Use Cache

```bash
# On client machines
echo 'Acquire::http { Proxy "http://cache-server:3142"; }' | sudo tee /etc/apt/apt.conf.d/01proxy

# Test
sudo apt update
```

## Configuration

### Customize Templates

Edit templates to match your environment:

1. **Update IP addresses** - Replace 10.0.x.x with your subnet
2. **Update domain names** - Replace company.com with your domain
3. **Adjust thresholds** - Modify timeout and cache sizes for your needs

### Common Customizations

#### DNS Cache
```yaml
# In templates/unbound.conf
local-zone: "your-domain.internal" static
local-data: "service.your-domain.internal A 10.1.2.3"
```

#### Load Balancer
```yaml
# In templates/haproxy.cfg
server app1 10.1.2.10:80 check
server app2 10.1.2.11:80 check
```

## Troubleshooting

### DNS Issues
```bash
# Check DNS cache status
sudo unbound-control stats

# Flush DNS cache
sudo unbound-control flush_zone internal.company.com
```

### Service Health
```bash
# Check HAProxy
sudo systemctl status haproxy
sudo haproxy -c -f /etc/haproxy/haproxy.cfg

# Check Keepalived  
sudo systemctl status keepalived
ip addr show | grep -E "10\.0\."
```

### Cache Issues
```bash
# APT cache logs
sudo tail -f /var/log/apt-cacher-ng/apt-cacher.log

# Check cache usage
sudo du -sh /var/cache/apt-cacher-ng/
```

## Performance Testing

### Test DNS Speed
```bash
# Compare DNS speeds
time dig internal.company.com @127.0.0.1
time dig internal.company.com @8.8.8.8
```

### Test Bandwidth
```bash
# Run iperf3 server on target
iperf3 -s

# Run iperf3 client from another machine
iperf3 -c <server-ip> -t 10
```

### Test Package Cache
```bash
# Monitor APT cache hits
sudo tail -f /var/log/apt-cacher-ng/apt-cacher.log | grep "Cache hit"
```

## Security Notes

1. **Change default passwords** - Update auth_pass in keepalived.conf
2. **Restrict access** - Limit cache servers to internal network
3. **Use TLS** - Add certificates to HAProxy for HTTPS
4. **Monitor logs** - Check for unauthorized access attempts

## Network Requirements

### Subnet Example
```
10.0.0.0/24 - Gateway and core services
10.0.1.0/24 - GitLab and CI/CD
10.0.2.0/24 - Nexus and registry
10.0.3.0/24 - Monitoring and logging
```

### Service IPs
- DNS Cache: 10.0.0.1:53
- APT Cache: 10.0.0.1:3142
- HAProxy: 10.0.0.1:80/443
- GitLab: 10.0.1.10, 10.0.1.11
- Nexus: 10.0.2.10, 10.0.2.11
