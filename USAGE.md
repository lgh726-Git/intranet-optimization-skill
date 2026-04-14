# Intranet Optimization Usage Guide

## Real-World Example

### Scenario: Optimizing a Development Network

Your team complains that:
- Git clone operations are slow (2MB/s)
- Package installations take too long (5+ minutes)
- DNS resolution is slow (150ms+)
- Services occasionally lose connectivity

### Step 1: Run Diagnostics

```bash
cd ~/.hermes/skills/intranet-optimization/scripts
./quick-diagnose.sh
```

Sample output:
```
=== Intranet Quick Diagnostics ===
Time: Tue Apr 14 11:35:00 CST 2026
Hostname: dev-gateway
IP: 10.0.0.5

--- DNS Resolution Test ---
internal.company.com: 150ms (SLOW!)
gitlab.internal: 145ms (SLOW!)
registry.internal: 148ms (SLOW!)

--- Service Connectivity Test ---
10.0.1.10:80: OK
10.0.1.10:22: OK
10.0.2.10:5000: OK

--- System Load Check ---
Load average: 0.25, 0.30, 0.28
Memory: 4.2GB/16GB (26%)
```

### Step 2: Deploy DNS Cache (root required)

This will solve the 150ms DNS resolution delays.

```bash
sudo ./setup-dns.sh
```

After installation, test DNS performance:

```bash
dig gitlab.internal @127.0.0.1
```

Expected improvement: 150ms → 15ms (10x faster)

### Step 3: Deploy APT/YUM Cache Server

On the cache server (10.0.0.1):

```bash
sudo ./setup-cache.sh
```

On client machines, configure APT to use the cache:

```bash
# Add to /etc/apt/apt.conf.d/01proxy
echo 'Acquire::http { Proxy "http://10.0.0.1:3142"; }' | sudo tee /etc/apt/apt.conf.d/01proxy

# Test speed
sudo apt update
```

Expected improvement: 5 minutes → 30 seconds (10x faster)

### Step 4: Optimize Network Parameters

Apply system-level network optimizations:

```bash
sudo ./optimize-network.sh
```

This applies:
- TCP BBR congestion control
- Optimized buffer sizes
- TCP keepalive tuning
- Interface optimization

### Step 5: Configure Git Proxy

For teams behind corporate proxy:

```bash
./configure-git-proxy.sh proxy.company.com 8080 gitlab.internal.company.com
```

This configures Git to use the proxy for GitHub/GitLab while bypassing for internal GitLab.

### Step 6: Deploy Continuous Monitoring

Set up monitoring to catch issues early:

```bash
# Test monitoring script
python3 monitor-intranet.py --once

# Run continuously (in background)
nohup python3 monitor-intranet.py > /var/log/intranet-monitor.log 2>&1 &

# Set up log rotation
echo "/var/log/intranet-monitor.log {
    daily
    rotate 7
    compress
    missingok
}" | sudo tee /etc/logrotate.d/intranet-monitor

# Set up alerting
./scripts/monitor-intranet.py 2>&1 | grep -E '"status": "down"' && \
  echo "ALERT: Services are down" | mail -s "Intranet Alert" admin@company.com
```

### Step 7: Deploy High Availability (Advanced)

For critical services like GitLab, deploy HAProxy + Keepalived:

```bash
# On load balancer (10.0.0.1, 10.0.0.2)
sudo apt install haproxy keepalived

# Copy template configurations
sudo cp templates/haproxy.cfg /etc/haproxy/haproxy.cfg
sudo cp templates/keepalived.conf /etc/keepalived/keepalived.conf

# Edit configurations to match your environment
sudo nano /etc/haproxy/haproxy.cfg
sudo nano /etc/keepalived/keepalived.conf

# Restart services
sudo systemctl restart haproxy keepalived
sudo systemctl enable haproxy keepalived
```

## Expected Results

After implementing all optimizations:

| Metric | Before | After | Improvement |
|--------|--------|-------|-------------|
| DNS Resolution | 150ms | 15ms | 10x faster |
| Git Clone Speed | 2MB/s | 20MB/s | 10x faster |
| APT Install Time | 5min | 30s | 10x faster |
| Service Downtime | 5min/month | <10s/month | 30x better |
| Bandwidth Usage | 40% | 85% | 2x efficiency |

## Troubleshooting Common Issues

### DNS Cache Not Working

```bash
# Check Unbound status
sudo systemctl status unbound
sudo unbound-control stats | grep num.queries

# Check if listening on port 53
sudo netstat -tulpn | grep :53

# Test directly
dig @127.0.0.1 google.com
```

### APT Cache Not Caching

```bash
# Check apt-cacher-ng status
sudo systemctl status apt-cacher-ng

# Review logs
sudo tail -f /var/log/apt-cacher-ng/apt-cacher.log

# Check cache directory
sudo du -sh /var/cache/apt-cacher-ng/

# Test from client
curl http://10.0.0.1:3142/acng-report.html
```

### Keepalived VIP Not Floating

```bash
# Check Keepalived status
sudo systemctl status keepalived

# View logs
sudo journalctl -u keepalived -f

# Check current VIP
ip addr show | grep -E "10\\.0\\.0\\.100"

# Manually trigger failover
sudo systemctl stop keepalived  # on MASTER
```

### Slow DNS After Local Cache

```bash
# Verify /etc/resolv.conf
 cat /etc/resolv.conf
# Should show: nameserver 127.0.0.1

# Check if immutable (prevents NetworkManager overwrite)
lsattr /etc/resolv.conf  # Should show 'i' flag

# If not immutable, make it so
sudo chattr +i /etc/resolv.conf
```

## Customization

### 1. Update IP Addresses

Edit templates to match your subnet:

```bash
sed -i 's/10\.0\.1\.10/10.1.2.10/g' templates/*.conf
sed -i 's/10\.0\.2\.10/10.2.3.10/g' templates/*.conf
```

### 2. Add Custom Services

Edit scripts to monitor your services:

```bash
# In scripts/monitor-intranet.py
SERVICES = [
    ("10.0.0.1", "53", "dns"),
    ("10.0.1.10", "80", "gitlab-http"),
    ("10.0.1.10", "22", "gitlab-ssh"),
    ("10.0.2.10", "8081", "nexus"),
    # Add your services here
    ("10.0.5.10", "9000", "custom-app"),  # New service
]
```

### 3. Create Cron Jobs

```bash
# Daily diagnostics at 8 AM
echo "0 8 * * * /home/user/.hermes/skills/intranet-optimization/scripts/quick-diagnose.sh >> /var/log/intranet-diagnostics.log" | crontab -

# Weekly optimization check
echo "0 2 * * 0 /home/user/.hermes/skills/intranet-optimization/scripts/intranet-optimizer.sh 7" | crontab -
```

## Integration with Existing Tools

### Prometheus + Grafana

```yaml
# scrape_configs in prometheus.yml
scrape_configs:
  - job_name: 'intranet-monitor'
    static_configs:
      - targets: ['localhost:9100']
    metrics_path: /probe
    params:
      module: [icmp]  # Ping check
    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: 127.0.0.1:9115  # blackbox_exporter
```

### Ansible Deployment

```bash
# Create Ansible playbook
ansible-playbook -i inventory.ini deploy-intranet.yml
```

Example playbook:
```yaml
---
- name: Deploy Intranet Optimizations
  hosts: gateway_servers
  become: yes
  
  tasks:
    - name: Install DNS cache
      import_tasks: tasks/dns-cache.yml
      
    - name: Install package cache
      import_tasks: tasks/apt-cache.yml
      
    - name: Configure network optimization
      import_tasks: tasks/network-tuning.yml
      
    - name: Deploy monitoring scripts
      copy:
        src: monitor-intranet.py
        dest: /usr/local/bin/
        mode: '0755'
      
    - name: Setup monitoring cron
      cron:
        name: "Intranet monitoring"
        minute: "*/5"
        job: "/usr/local/bin/monitor-intranet.py --once | logger -t intranet-monitor"
```

## Performance Benchmarks

Run benchmarks before and after optimization:

```bash
# DNS benchmark
for i in {1..10}; do
  dig gitlab.internal | grep "Query time"
done

# Git benchmark
time git clone http://gitlab.internal/project.git

# Package install benchmark
time sudo apt install --reinstall hello

# Full network test
./quick-diagnose.sh > before-optimization.log
# ... apply optimizations ...
./quick-diagnose.sh > after-optimization.log

# Compare
diff before-optimization.log after-optimization.log
```

## Maintenance

### Weekly Tasks
- Check monitoring logs for service degradations
- Review cache hit rates
- Check disk space on cache servers

### Monthly Tasks
- Review HAProxy/Keepalived logs for failovers
- Update template configurations if infrastructure changes
- Rotate logs and review disk usage

### Quarterly Tasks
- Performance benchmark and comparison
- Review and optimize cache sizes based on usage patterns
- Update IP addresses if network topology changes
- Security review of proxy configurations

## Support

For issues or questions:
1. Check logs in `/var/log/`
2. Run `./quick-diagnose.sh` for system health
3. Review template configurations for accuracy
4. Check GitHub issues for known problems
