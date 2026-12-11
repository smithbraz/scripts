#!/usr/bin/env bash
# Description: Ping Sweep Linux
# ping_sweep.sh 192.168.0.1/24
# Creator: Smith Braz 5M1TH 
# Date: 11 - Dec - 2026
# Usage: $ chmod +x ping_sweep.sh && ./ping_sweep.sh 192.168.0.1/24

set -u
CIDR="${1:?uso: $0 <ip>/<bits>}"
IP="${CIDR%/*}"; BITS="${CIDR#*/}"
[[ "$BITS" =~ ^[0-9]+$ ]] && (( BITS>=16 && BITS<=30 )) || { echo "prefixo inválido"; exit 1; }
IFS=. read -r o1 o2 o3 o4 <<< "$IP"
case $BITS in
  24) base="$o1.$o2.$o3"; range=254; mask=4 ;;
  23) base="$o1.$o2.0";   range=510; mask=3 ;;
  22) base="$o1.$o2.0";   range=1022; mask=2 ;;
  16) base="$o1.$o2.0";   range=65534; mask=2 ;;
  *)  echo "use /16, /22, /23 ou /24"; exit 1 ;;
esac

hosts=()
if [ "$mask" = 4 ]; then
  for i in $(seq 1 254); do hosts+=("$base.$i"); done
else
  for b in $(seq 0 255); do
    for i in $(seq 1 254); do
      case $mask in
        3) [[ $b -ge 1 && $b -le 2 ]] && hosts+=("$o1.$o2.$b.$i") ;;
        2) hosts+=("$o1.$b.$i") ;;
      esac
    done
  done
fi

echo "Varrendo ${#hosts[@]} hosts em $CIDR..."
printf '%s\n' "${hosts[@]}" | xargs -P 64 -I{} bash -c '
  ping -c1 -W1 "{}" >/dev/null 2>&1 && echo "{} UP"' | tee sweep.txt
echo "Hosts ativos: $(wc -l < sweep.txt)"
