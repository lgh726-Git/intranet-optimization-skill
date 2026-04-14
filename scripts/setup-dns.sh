#!/bin/bash
# DNS Cache Setup Script
# Deploys Unbound local DNS cache server

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "=== DNS Cache Setup ==="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Please run as root${NC}"
    exit 1
fi

# Detect OS
if [ -f /etc/debian_version ]; then
    OS="debian"
    PKG_CMD="apt-get"
elif [ -f /etc/redhat-release ]; then
    OS="redhat"
    PKG_CMD="yum"
else
    echo -e "${RED}Unsupported OS${NC}"
    exit 1
fi

# Install Unbound
echo "Installing Unbound..."
$PKG_CMD update -qq
$PKG_CMD install -y unbound

# Configure Unbound for intranet
echo "Configuring Unbound..."
cat > /etc/unbound/unbound.conf.d/intranet.conf << 'EOF'
server:
  verbosity: 1
  num-threads: 4
  interface: 0.0.0.0
  interface: ::0
  port: 53
  do-ip4: yes
  do-ip6: yes
  do-udp: yes
  do-tcp: yes
  
  # Cache settings
  msg-cache-size: 128m
  rrset-cache-size: 256m
  cache-max-ttl: 86400
  cache-min-ttl: 300
  
  # Security
  hide-identity: yes
  hide-version: yes
  
  # Intranet zones (customize these)
  local-zone: "internal.company.com" static
  local-data: "gateway.internal.company.com A 10.0.0.1"
  local-data: "gitlab.internal.company.com A 10.0.1.10"
  local-data: "nexus.internal.company.com A 10.0.2.10"
  
  # Forward unknown queries to upstream
  forward-zone:
    name: "."
    forward-addr: 8.8.8.8
    forward-addr: 8.8.4.4
    forward-addr: 1.1.1.1
EOF

# Create systemd override for port binding
mkdir -p /etc/systemd/system/unbound.service.d
cat > /etc/systemd/system/unbound.service.d/override.conf << 'EOF'
[Service]
AmbientCapabilities=CAP_NET_BIND_SERVICE
EOF

# Restart Unbound
systemctl daemon-reload
systemctl restart unbound
systemctl enable unbound

# Configure resolv.conf to use local DNS
echo "Configuring system DNS..."
echo "nameserver 127.0.0.1" > /etc/resolv.conf

# Backup original resolv.conf
cp /etc/resolv.conf /etc/resolv.conf.backup

# Make resolv.conf immutable (prevent NetworkManager from overwriting)
chattr +i /etc/resolv.conf

echo ""
echo -e "${GREEN}DNS cache setup complete!${NC}"
echo "DNS is now caching at 127.0.0.1"
echo "Test with: dig google.com"

# Show statistics
echo ""
echo "Cache statistics:"
unbound-control stats_noreset | grep -E "total.num.cache|total.num.recursor"
