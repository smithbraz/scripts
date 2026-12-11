#!/usr/bin/env bash
# Description: Fast and Basic Enumerator Linux Hosts
# enum_local.sh — enumeração rápida de host Linux
# Creator: Smith Braz 5M1TH 
# Date: 11 - Dec - 2026
# Usage: $ chmod +x enum_local.sh && ./enum_local.sh | tee /tmp/enum.txt

set -u

echo "=== HOSTNAME ==="; hostname; cat /etc/hostname 2>/dev/null
echo "=== SO / KERNEL ==="; uname -a; cat /etc/os-release 2>/dev/null; cat /proc/version
echo "=== ARQUITETURA / CPU ==="; uname -m; lscpu 2>/dev/null | grep -E 'Architecture|Model name|^CPU\(s\)'
echo "=== USUARIO ATUAL ==="; whoami; id; groups
echo "=== USUARIOS LOCAIS ==="; cut -d: -f1,3,7 /etc/passwd
echo "=== GRUPOS ==="; cat /etc/group
echo "=== SUDO ==="; sudo -n -l 2>/dev/null || echo "(sem sudo)"
echo "=== INTERFACES ==="; ip -br a 2>/dev/null || ifconfig -a
echo "=== IPs ==="; ip -4 -o addr 2>/dev/null | awk '{print $2, $4}'
echo "=== ROTAS ==="; ip route 2>/dev/null
echo "=== PORTAS EM ESCUTA ==="
(ss -tulpn 2>/dev/null || netstat -tulpn 2>/dev/null) | grep -E 'LISTEN|UNCONN'
echo "=== SUID ==="; find / -perm -4000 -type f 2>/dev/null | head -50
echo "=== SGID ==="; find / -perm -2000 -type f 2>/dev/null | head -50
echo "=== CRON ==="; crontab -l 2>/dev/null; ls -la /etc/cron.* 2>/dev/null
echo "=== HISTORICO ==="; tail -n 30 ~/.bash_history 2>/dev/null
echo "=== FIM ==="
