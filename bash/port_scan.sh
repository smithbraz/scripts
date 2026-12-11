#!/usr/bin/env bash
# Description: Port Scanner Linux
# port_scan.sh 192.168.0.1 [porta|inicio-fim]
# Creator: Smith Braz 5M1TH 
# Date: 11 - Dec - 2026
# Usage: $ chmod +x port_scan.sh && ./port_scan.sh 192.168.0.1

set -u
TARGET="${1:?uso: $0 <ip> [porta|inicio-fim]}"
PORTS="${2:-1-65535}"
TIMEOUT="${TIMEOUT:-1}"
PARALLEL="${PARALLEL:-300}"
OUT="scan_${TARGET}.txt"

if [[ "$PORTS" =~ ^([0-9]+)-([0-9]+)$ ]]; then
  P_START="${BASH_REMATCH[1]}"; P_END="${BASH_REMATCH[2]}"
elif [[ "$PORTS" =~ ^[0-9]+$ ]]; then
  P_START="$PORTS"; P_END="$PORTS"
else
  echo "faixa invalida: $PORTS (use 80 ou 1-1024)" >&2; exit 1
fi
(( P_START >= 1 && P_END <= 65535 && P_START <= P_END )) || { echo "portas fora de 1-65535" >&2; exit 1; }

if command -v nc >/dev/null 2>&1; then
  scan() { nc -z -w "$TIMEOUT" "$TARGET" "$1" 2>/dev/null && echo "$1"; }
else
  scan() { timeout "$TIMEOUT" bash -c 'exec 3<>"/dev/tcp/$1/$2"' _ "$TARGET" "$1" 2>/dev/null && echo "$1"; }
fi
if ! export -f scan 2>/dev/null; then
  echo "falha ao exportar a funcao (bash muito antigo?)" >&2; exit 1
fi
export TARGET TIMEOUT

echo "Escaneando $TARGET portas $P_START-$P_END (paralelismo $PARALLEL, timeout ${TIMEOUT}s)..."
: > "$OUT"
seq "$P_START" "$P_END" \
  | xargs -P "$PARALLEL" -n1 bash -c 'scan "$@"' _ \
  | sort -n | tee "$OUT"
echo "Abertas: $(wc -l < "$OUT")"
