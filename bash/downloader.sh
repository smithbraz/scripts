#!/usr/bin/env bash
# Description: Web File Downloader
# Creator: Smith Braz 5M1TH 
# Date: 11 - Dec - 2026
# Usage: $ chmod +x downloader.sh && ./downloader.sh https://www.google.com/robots.txt /tmp/robots.txt

set -u
URL="${1:?uso: $0 <url> [destino]}"
DEST="${2:-$(basename "${URL%%\?*}")}"
echo "[*] Baixando $URL -> $DEST"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL --retry 2 -o "$DEST" "$URL"
elif command -v wget >/dev/null 2>&1; then
  wget -q --tries=2 -O "$DEST" "$URL"
else
  echo "curl/wget ausentes"; exit 1
fi
[ -s "$DEST" ] && echo "[+] OK: $(wc -c < "$DEST") bytes" || { echo "[-] falha"; exit 1; }
