#!/bin/bash
# Intranet Optimization Orchestrator
# Main script to run all optimizations

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

show_menu() {
    echo "=== Intranet Optimization Menu ==="
    echo "1) Run quick diagnostics"
    echo "2) Setup DNS cache"
    echo "3) Setup package cache"
    echo "4) Optimize network parameters"
    echo "5) Configure Git proxy"
    echo "6) Run continuous monitor"
    echo "7) Run all optimizations"
    echo "8) Exit"
    echo ""
}

run_diagnostics() {
    echo -e "${YELLOW}Running quick diagnostics...${NC}"
    "$SCRIPT_DIR/quick-diagnose.sh"
}

setup_dns() {
    echo -e "${YELLOW}Setting up DNS cache...${NC}"
    if [ "$EUID" -ne 0 ]; then
        sudo "$SCRIPT_DIR/setup-dns.sh"
    else
        "$SCRIPT_DIR/setup-dns.sh"
    fi
    echo -e "${GREEN}DNS cache setup complete${NC}"
}

setup_cache() {
    echo -e "${YELLOW}Setting up package cache...${NC}"
    if [ "$EUID" -ne 0 ]; then
        sudo "$SCRIPT_DIR/setup-cache.sh"
    else
        "$SCRIPT_DIR/setup-cache.sh"
    fi
    echo -e "${GREEN}Package cache setup complete${NC}"
}

optimize_network() {
    echo -e "${YELLOW}Optimizing network parameters...${NC}"
    if [ "$EUID" -ne 0 ]; then
        sudo "$SCRIPT_DIR/optimize-network.sh"
    else
        "$SCRIPT_DIR/optimize-network.sh"
    fi
    echo -e "${GREEN}Network optimization complete${NC}"
}

configure_git_proxy() {
    echo -e "${YELLOW}Configuring Git proxy...${NC}"
    read -p "Enter proxy host [proxy.internal.company.com]: " proxy_host
    read -p "Enter proxy port [8080]: " proxy_port
    read -p "Enter internal GitLab host [gitlab.internal.company.com, or 'none']: " gitlab_host
    
    proxy_host="${proxy_host:-proxy.internal.company.com}"
    proxy_port="${proxy_port:-8080}"
    gitlab_host="${gitlab_host:-gitlab.internal.company.com}"
    
    "$SCRIPT_DIR/configure-git-proxy.sh" "$proxy_host" "$proxy_port" "$gitlab_host"
    echo -e "${GREEN}Git proxy configuration complete${NC}"
}

run_monitor() {
    echo -e "${YELLOW}Starting continuous monitor (Ctrl+C to stop)...${NC}"
    "$SCRIPT_DIR/monitor-intranet.py"
}

run_all() {
    echo -e "${YELLOW}Running all optimizations...${NC}"
    run_diagnostics
    setup_dns
    setup_cache
    optimize_network
    echo -e "${GREEN}All optimizations complete!${NC}"
}

main() {
    while true; do
        show_menu
        read -p "Select option [1-8]: " choice
        
        case $choice in
            1)
                run_diagnostics
n                ;;
            2)
                setup_dns
                ;;
            3)
                setup_cache
                ;;
            4)
                optimize_network
                ;;
            5)
                configure_git_proxy
                ;;
            6)
                run_monitor
                ;;
            7)
                run_all
                ;;
            8)
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid option${NC}"
                ;;
        esac
        
        echo ""
        read -p "Press Enter to continue..."
        clear
    done
}

# Run main if script called directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main
fi
