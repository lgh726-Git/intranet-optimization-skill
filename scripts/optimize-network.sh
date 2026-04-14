#!/bin/bash
# Network Optimization Script
# Applies various network optimization techniques

set -e

echo "=== Network Optimization ==="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root for system-level optimizations"
fi

# Optimize sysctl parameters
echo "Optimizing network sysctl parameters..."

# TCP buffer sizes
cat >> /etc/sysctl.conf << 'EOF'

# Network optimization settings
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.ipv4.tcp_rmem = 4096 87380 16777216
net.ipv4.tcp_wmem = 4096 65536 16777216
net.ipv4.tcp_congestion_control = bbr
net.ipv4.tcp_mtu_probing = 1

# Connection optimization
net.ipv4.tcp_slow_start_after_idle = 0
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 15
net.ipv4.ip_local_port_range = 1024 65535

# Buffer optimization
net.core.netdev_max_backlog = 5000
net.ipv4.tcp_max_syn_backlog = 2048

# Keepalive optimization
net.ipv4.tcp_keepalive_time = 600
net.ipv4.tcp_keepalive_probes = 3
net.ipv4.tcp_keepalive_intvl = 15
EOF

sysctl -p

# Optimize interface settings
echo "Optimizing network interfaces..."
for iface in $(ip -o link show | awk -F': ' '{print $2}' | grep -E '^eth|^en|^bond'); do
  echo "Optimizing $iface..."
  # Increase ring buffer
  ethtool -G "$iface" rx 4096 tx 4096 2>/dev/null || true
  
  # Enable offloading
  ethtool -K "$iface" gso on gro on tso on 2>/dev/null || true
  
  # Set speed/duplex (if supported)
  ethtool -s "$iface" speed 1000 duplex full 2>/dev/null || true
done

# Optimize MTU
echo "Optimizing MTU..."
# Detect optimal MTU for common hosts
for host in 10.0.0.1 8.8.8.8; do
  echo "Testing optimal MTU to $host..."
  for mtu in 1500 1492 1472; do
    if ping -M do -s "$mtu" -c 1 "$host" &>/dev/null; then
      echo "Found working MTU: $((mtu + 28))"
      break
    fi
  done
done

# Disable IPv6 if not needed (optional)
if [ "$DISABLE_IPV6" = "true" ]; then
  echo "Disabling IPv6..."
  cat >> /etc/sysctl.conf << 'EOF'
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
EOF
  sysctl -p
fi

echo ""
echo "Network optimization applied successfully!"
echo "Some changes may require a reboot to take full effect."

echo ""
echo "Current sysctl network settings:"
sysctl net.ipv4.tcp_congestion_control
sysctl net.core.rmem_max
