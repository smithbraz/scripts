# downloader.ps1 https://www.google.com/robots.txt [destino]
# Description: Web File Downloader Powershell
# Creator: Smith Braz 5M1TH 
# Date: 11 - Dec - 2026
# Usage: powershell -ep bypass -File .\downloader.ps1 https://www.google.com/robots.txt robots.txt

param([Parameter(Mandatory)][string]$Url,[string]$Dest = (Split-Path $Url -Leaf))
Write-Host "[*] Baixando $Url -> $Dest"
try {
  Invoke-WebRequest -Uri $Url -OutFile $Dest -UseBasicParsing -MaximumRetryCount 2
  Write-Host "[+] OK: $((Get-Item $Dest).Length) bytes"
} catch {
  # fallback: BITS (LOLBin, funciona onde IWR é bloqueado)
  Start-BitsTransfer -Source $Url -Destination $Dest
  Write-Host "[+] OK via BITS"
}
