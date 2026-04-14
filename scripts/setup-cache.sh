#!/bin/bash
# Package Cache Setup Script
# Configures APT/YUM cache server

set -e

echo "=== Package Cache Setup ==="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root"
    exit 1
fi

# Detect OS
if [ -f /etc/debian_version ]; then
    OS="debian"
    setup_apt
elif [ -f /etc/redhat-release ]; then
    OS="redhat"
    setup_yum
else
    echo "Unsupported OS"
    exit 1
fi

setup_apt() {
    echo "Setting up APT cache (apt-cacher-ng)..."
    apt-get update -qq
    apt-get install -y apt-cacher-ng
    
    # Optimize configuration
    cat > /etc/apt-cacher-ng/acng.conf << 'EOF'
CacheDir: /var/cache/apt-cacher-ng
LogDir: /var/log/apt-cacher-ng
Port: 3142
ReportPage: acng-report.html
VerboseLog: 1
LogDefault: /var/log/apt-cacher-ng/apt-cacher.log
LocalDirs: acng-doc /usr/share/doc/apt-cacher-ng

# Debian mirrors
Remap-debrep: file:deb_mirror*.gz /debian http://deb.debian.org/debian
Remap-debrep: file:backends_debian /debian http://deb.debian.org/debian

# Ubuntu mirrors
Remap-uburep: file:ubuntu_mirrors /ubuntu http://archive.ubuntu.com/ubuntu
Remap-uburep: file:backends_ubuntu /ubuntu http://archive.ubuntu.com/ubuntu

# Security updates
Remap-secdeb: security.debian.org http://security.debian.org/
Remap-secubu: security.ubuntu.com http://security.ubuntu.com/

# Docker registry cache (optional)
# ExViaCache: *
EOF

    systemctl restart apt-cacher-ng
    systemctl enable apt-cacher-ng
    
    # Configure clients
    echo "APT cache server running at http://$(hostname -I | awk '{print $1}'):3142"
    echo "Add this to client /etc/apt/apt.conf.d/01proxy:"
    echo "Acquire::http { Proxy "http://$(hostname -I | awk '{print $1}'):3142"; }"
}

setup_yum() {
    echo "Setting up YUM cache (Nginx-based)..."
    yum install -y nginx createrepo
    
    # Create cache directories
    mkdir -p /var/www/yum-cache/{centos,epel}
    
    # Configure Nginx
    cat > /etc/nginx/conf.d/yum-cache.conf << 'EOF'
server {
    listen 3142;
    server_name _;
    root /var/www/yum-cache;
    autoindex on;
    
    location / {
        try_files $uri @mirror;
    }
    
    location @mirror {
        proxy_pass $scheme://$host$request_uri;
        proxy_store /var/www/yum-cache$request_uri;
        proxy_store_access user:rw group:rw all:r;
    }
}
EOF

    systemctl restart nginx
    systemctl enable nginx
    
    # Configure clients
    echo "YUM cache server running at http://$(hostname -I | awk '{print $1}'):3142"
    echo "Add mirrorlist to client repo files"
}

echo ""
echo "Package cache setup complete!"
echo "Clients need to be configured to use this cache server."
