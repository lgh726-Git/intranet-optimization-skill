#!/usr/bin/env python3
"""
Intranet Continuous Monitor
Monitors network services and reports health status
"""

import time
import subprocess
import json
import sys
from datetime import datetime
from typing import Dict, List, Tuple

SERVICES = [
    ("10.0.0.1", "53", "dns"),
    ("10.0.1.10", "80", "gitlab-http"),
    ("10.0.1.10", "22", "gitlab-ssh"),
    ("10.0.2.10", "8081", "nexus"),
    ("10.0.2.10", "443", "nexus-https"),
]

def check_service(host: str, port: str, timeout: int = 3) -> Tuple[bool, float]:
    """Check service health"""
    start = time.time()
    try:
        subprocess.run(
            ["nc", "-zv", "-w", str(timeout), host, port],
            check=True,
            capture_output=True,
            timeout=timeout + 1
        )
        duration = (time.time() - start) * 1000  # Convert to ms
        return True, duration
    except (subprocess.CalledProcessError, subprocess.TimeoutExpired):
        duration = (time.time() - start) * 1000
        return False, duration

def measure_latency(host: str) -> float:
    """Measure network latency"""
    try:
        result = subprocess.run(
            ["ping", "-c", "3", "-W", "1", host],
            capture_output=True,
            text=True,
            timeout=5
        )
        if result.returncode == 0:
            for line in result.stdout.split("\n"):
                if "min/avg/max" in line:
                    parts = line.split("/")
                    if len(parts) >= 5:
                        return float(parts[4].split()[0])
    except:
        pass
    return None

def run_checks() -> Dict:
    results = {
        "timestamp": datetime.now().isoformat(),
        "hostname": subprocess.run(["hostname"], capture_output=True, text=True).stdout.strip(),
        "services": {},
        "summary": {"up": 0, "down": 0}
    }
    
    for host, port, name in SERVICES:
        is_up, duration = check_service(host, port)
        latency = measure_latency(host) if is_up else None
        
        results["services"][name] = {
            "host": host,
            "port": port,
            "status": "up" if is_up else "down",
            "check_duration_ms": round(duration, 2),
            "ping_latency_ms": latency,
        }
        
        if is_up:
            results["summary"]["up"] += 1
        else:
            results["summary"]["down"] += 1
    
    return results

def main():
    if len(sys.argv) > 1 and sys.argv[1] == "--once":
        result = run_checks()
        print(json.dumps(result, indent=2))
    else:
        print(f"Starting continuous monitor... Press Ctrl+C to stop", file=sys.stderr)
        while True:
            try:
                result = run_checks()
                print(json.dumps(result))
                sys.stdout.flush()
                time.sleep(30)
            except KeyboardInterrupt:
                print("\nMonitoring stopped", file=sys.stderr)
                break

if __name__ == "__main__":
    main()
