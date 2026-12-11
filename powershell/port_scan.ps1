# port_scan.ps1 192.168.0.1 [-Banner]
# Creator: Smith Braz 5M1TH 
# Date: 11 - Dec - 2026
# Usage: powershell -ep bypass -File .\port_scan.ps1 192.168.0.1
# Or:
# Usage: powershell -ep bypass -File .\port_scan.ps1 192.168.0.1 -Banner

param(
  [Parameter(Mandatory)][string]$Target,
  [int]$Timeout = 400,
  [int]$Batch   = 200,
  [switch]$Banner
)

$enc = [Text.Encoding]::ASCII
$out = "scan_$Target.txt"
Set-Content -Path $out -Value $null

function Get-Banner($client) {
  try {
    $s = $client.GetStream(); $s.ReadTimeout = 300
    $b = New-Object byte[] 256
    $n = $s.Read($b, 0, 256)
    if ($n -gt 0) { ([Text.Encoding]::ASCII.GetString($b, 0, $n) -replace '[^\x20-\x7E]', '.').Trim() }
  } catch {}
}

Write-Host "Escaneando $Target 1-65535 (timeout ${Timeout}ms, lote $Batch)..."

for ($start = 1; $start -le 65535; $start += $Batch) {
  $end = [Math]::Min($start + $Batch - 1, 65535)
  $set = @()

  for ($p = $start; $p -le $end; $p++) {
    $c = New-Object Net.Sockets.TcpClient
    try { $t = $c.ConnectAsync($Target, $p) } catch { $c.Dispose(); continue }
    $set += [pscustomobject]@{ Port = $p; C = $c; T = $t }
  }

  foreach ($x in $set) {
    try {
      if ($x.T.Wait($Timeout) -and $x.T.Result) {
        $line = "$($x.Port)"
        if ($Banner) {
          $b = Get-Banner $x.C
          if ($b) { $line = "$($x.Port)`t$b" }
        }
        Write-Host $line -ForegroundColor Green
        Add-Content -Path $out -Value $line
      }
    } catch {}
    $x.C.Dispose()
  }
}
Write-Host "Abertas: $((Get-Content $out | Measure-Object).Count)"
