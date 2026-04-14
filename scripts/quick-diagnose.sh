#!/bin/bash
# Quick Intranet Diagnostics
# Usage: ./quick-diagnose.sh

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "=== Intranet Quick Diagnostics ==="
echo "Time: $(date)"
echo "Hostname: $(hostname)"
echo "IP: $(hostname -I | tr ' ' ',')"
echo ""

# Test DNS resolution
echo "--- DNS Resolution Test ---"
DOMAINS=("internal.company.com" "gitlab.internal" "nexus.internal" "registry.internal")
for domain in "${DOMAINS[@]}"; do
  echo -n "$domain: "
  if TIME=$(dig +time=2 +tries=1 +short "$domain" 2>/dev/null); then
    if [ ! -z "$TIME" ]; then
      echo -e "${GREEN}OK${NC} ($(dig +time=2 +tries=1 $domain | grep 'Query time' | awk '{print $3}'))"
    else
      echo -e "${YELLOW}N/A${NC}"
    fi
  else
    echo -e "${RED}FAIL${NC}"
  fi
done
echo ""

# Test service connectivity
echo "--- Service Connectivity Test ---"
SERVICES=("10.0.0.1:53" "10.0.1.10:80" "10.0.1.10:22" "10.0.2.10:8081" "10.0.2.10:443")
for service in "${SERVICES[@]}"; do
  IFS=':' read -r host port <<< "$service"
  echo -n "$service: "
  if nc -zv -w 2 "$host" "$port" 2>&1 | grep -q "succeeded"; then
    echo -e "${GREEN}OK${NC}"
  else
    echo -e "${RED}FAIL${NC}"
  fi
done
echo ""

# Test bandwidth (if iperf3 is available)
echo "--- Bandwidth Test ---"
if command -v iperf3 &> /dev/null; then
  for server in "10.0.0.1" "10.0.1.10"; do
    echo -n "$server: "
    if OUTPUT=$(iperf3 -c "$server" -t 3 -f M -J 2>/dev/null); then
      SPEED=$(echo "$OUTPUT" | jq '.end.sum_sent.bits_per_second // 0 | tonumber / 1000000' 2>/dev/null || echo "0")
      echo -e "${GREEN}${SPEED} Mbps${NC}"
    else
      echo -e "${YELLOW}N/A${NC}"
    fi
  done
else
  echo "iperf3 not found, skipping bandwidth test"
fi
echo ""

# System load check
echo "--- System Load Check ---"
echo "Load average: $(uptime | awk -F'load average:' '{print $2}')"
echo "Memory: $(free -h | grep '^Mem:' | awk '{print $3 "/" $2 " (" int($3/$2*100) "%)"}')"
echo "Disk: $(df -h / | tail -1 | awk '{print $3 "/" $2 " (" $5 ")"}')"
echo ""

# Network interface errors
echo "--- Network Interface Errors ---"
for iface in $(ip -o link show | awk -F': ' '{print $2}' | grep -E '^eth|^en'); do
  ERRORS=$(ethtool -S "$iface" 2>/dev/null | grep -E 'errors|dropped' | awk '{sum+=$2} END {print sum+0}')
  echo "$iface: $ERRORS errors/dropped"
done

echo ""
echo "=== Diagnostics Complete ==="
