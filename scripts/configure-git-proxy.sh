#!/bin/bash
# Git Proxy Configuration Script
# Configures Git to use HTTP/HTTPS proxy

set -e

PROXY_HOST="${1:-proxy.internal.company.com}"
PROXY_PORT="${2:-8080}"
PROXY_URL="http://${PROXY_HOST}:${PROXY_PORT}"

echo "=== Git Proxy Configuration ==="
echo "Proxy: $PROXY_URL"
echo ""

# Check if git is installed
if ! command -v git &> /dev/null; then
    echo "Git is not installed. Please install Git first."
    exit 1
fi

# Configure global proxy
echo "Configuring global proxy..."
git config --global http.proxy "$PROXY_URL"
git config --global https.proxy "$PROXY_URL"

# Configure for common Git hosts
echo "Configuring for common Git hosts..."

# GitHub
git config --global http.https://github.com.proxy "$PROXY_URL"
git config --global http.https://gist.github.com.proxy "$PROXY_URL"

# GitLab
git config --global http.https://gitlab.com.proxy "$PROXY_URL"

# Bitbucket
git config --global http.https://bitbucket.org.proxy "$PROXY_URL"

# Configure for internal GitLab (customize these)
INTERNAL_GITLAB="${3:-gitlab.internal.company.com}"
if [ "$INTERNAL_GITLAB" != "none" ]; then
    git config --global http.https://${INTERNAL_GITLAB}.proxy ""  # Bypass proxy for internal
fi

# Optional: Configure proxy for SSH (requires corkscrew)
if command -v corkscrew &> /dev/null; then
    echo "Configuring SSH to use proxy..."
    mkdir -p ~/.ssh
    cat >> ~/.ssh/config << EOF

# Proxy configuration for Git over SSH
Host github.com gitlab.com bitbucket.org
  ProxyCommand corkscrew $PROXY_HOST $PROXY_PORT %h %p
EOF
fi

# Show current configuration
echo ""
echo "Current Git proxy configuration:"
git config --global --get-regexp http.*proxy

echo ""
echo "To disable proxy, run:"
echo "  git config --global --unset http.proxy"
echo "  git config --global --unset https.proxy"
"
