# ping_sweep.ps1 192.168.0.0/24
# Creator: Smith Braz 5M1TH 
# Date: 11 - Dec - 2026
# Usage: powershell -ep bypass -File .\ping_sweep.ps1 192.168.0.0/24

param([Parameter(Mandatory)][string]$Cidr,[int]$Batch=200,[int]$Timeout=1000)
$ip,$bits = $Cidr -split '/'; $bits = [int]$bits
if ($bits -lt 16 -or $bits -gt 30) { throw 'use prefixo /16 a /30' }

$o = $ip.Split('.')
$base = ([uint64]$o[0] -shl 24) -bor ([uint64]$o[1] -shl 16) -bor ([uint64]$o[2] -shl 8) -bor [uint64]$o[3]
$hostbits = 32 - $bits
$mask = ([uint64]1 -shl $hostbits) - 1
$net  = $base -band ([uint64]::MaxValue -bxor $mask)

$cur  = $net + 1
$last = $net + $mask - 1

while ($cur -le $last) {
    $end = [uint64][Math]::Min([uint64]($cur + [uint64]$Batch - 1), $last)
    $jobs = @()
    for ($a = $cur; $a -le $end; $a++) {
        $t = '{0}.{1}.{2}.{3}' -f (($a -shr 24) -band 255), (($a -shr 16) -band 255), (($a -shr 8) -band 255), ($a -band 255)
        $p = New-Object Net.NetworkInformation.Ping
        $jobs += [pscustomobject]@{ IP = $t; P = $p; T = $p.SendPingAsync($t, $Timeout) }
    }
    foreach ($j in $jobs) {
        try { if ($j.T.Wait($Timeout + 500) -and $j.T.Result.Status -eq 'Success') { "$($j.IP) UP" } } catch {}
        $j.P.Dispose()
    }
    $cur = $end + 1
}
