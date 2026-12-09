#!/bin/bash
# network_check.sh - Basic network diagnostics
# Usage: ./network_check.sh [host]
# Syllabus: IPv4 addressing, ping, DNS lookup, open ports (ss/netstat), troubleshooting

HOST="${1:-google.com}"

echo "===== NETWORK CHECK ====="
echo "--- IP addresses (IPv4) ---"
if command -v ip > /dev/null; then ip -4 -brief addr; else hostname -I; fi
echo
echo "--- Default gateway ---"
(command -v ip > /dev/null && ip route | grep default) || echo "  No default route found"
echo
echo "--- DNS resolution for $HOST ---"
if getent hosts "$HOST" > /dev/null; then
    echo "  [OK] $(getent hosts "$HOST" | head -n 1)"
else
    echo "  [FAIL] Could not resolve $HOST"
fi
echo
echo "--- Connectivity (ping 3 packets) ---"
if ping -c 3 -W 2 "$HOST" > /dev/null 2>&1; then
    echo "  [OK] $HOST is reachable"
else
    echo "  [FAIL] $HOST is not reachable (check network, DNS or firewall)"
fi
echo
echo "--- Listening TCP/UDP ports ---"
(ss -tuln 2>/dev/null || netstat -tuln 2>/dev/null) | head -n 15
