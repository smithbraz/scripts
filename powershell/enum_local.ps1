# enum_local.ps1 — enumeração de host Windows
# Creator: Smith Braz 5M1TH 
# Date: 11 - Dec - 2026
# Usage: powershell -ep bypass -File .\enum_local.ps1

function Write-Section($t){ Write-Host "`n=== $t ===" -ForegroundColor Cyan }

Write-Section "COMPUTADOR"; hostname
Write-Section "SO"
Get-CimInstance Win32_OperatingSystem | Select Caption,Version,BuildNumber,OSArchitecture
Write-Section "ARQUITETURA"; $env:PROCESSOR_ARCHITECTURE
Write-Section "USUARIO ATUAL"; whoami; whoami /priv; whoami /groups
Write-Section "USUARIOS LOCAIS"; Get-LocalUser | Select Name,Enabled,LastLogon
Write-Section "GRUPOS LOCAIS"; Get-LocalGroup | Select Name
Write-Section "ADMINISTRADORES"; Get-LocalGroupMember -Group Administrators -ErrorAction SilentlyContinue
Write-Section "INTERFACES"
Get-NetIPConfiguration | ForEach-Object { $_.InterfaceAlias; $_.IPv4Address.IPAddress }
Write-Section "ROTAS"; Get-NetRoute | Select DestinationPrefix,NextHop,InterfaceAlias
Write-Section "PORTAS ABERTAS"
Get-NetTCPConnection -State Listen | Select LocalAddress,LocalPort,OwningProcess,
  @{n='Processo';e={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).Name}}
Write-Section "AV"; Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntivirusProduct -ErrorAction SilentlyContinue | Select displayName
Write-Section "PATCHES"; Get-CimInstance Win32_QuickFixEngineering | Select HotFixID,InstalledOn
Write-Section "TAREFAS"; Get-ScheduledTask | Select TaskName,State
Write-Section "FIM"
