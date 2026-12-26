# Creates or clears one safe, reversible fault for a demo. Run inside GFF-CAD-01 as administrator.
param([Parameter(Mandatory)][ValidateSet('Spooler','Firewall','ServerName','Reset','Status')][string]$Fault)
if($env:COMPUTERNAME -ne 'GFF-CAD-01'){throw 'Refusing: only runs on GFF-CAD-01.'}
$hosts="$env:windir\System32\drivers\etc\hosts"; $bad='10.77.50.99 GFF-SRV-01 # GFF-DEMO'
function ClearHosts{ $k=@(Get-Content $hosts | Where-Object {$_ -notmatch 'GFF-DEMO'}); Set-Content $hosts $k; Clear-DnsClientCache }
switch($Fault){
 'Spooler'   {Set-Service Spooler -StartupType Disabled; Stop-Service Spooler -Force}
 'Firewall'  {Set-NetFirewallProfile -Profile Private -Enabled False}
 'ServerName'{ClearHosts; Add-Content $hosts $bad; Clear-DnsClientCache}
 'Reset'     {Set-Service Spooler -StartupType Automatic; Start-Service Spooler; Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True; ClearHosts}
}
$s=Get-Service Spooler
"Spooler: $($s.Status) / $($s.StartType)"
"Firewall: " + ((Get-NetFirewallProfile | ForEach-Object {"$($_.Name)=$($_.Enabled)"}) -join ' ')
"Bad server name entry present: " + [bool](Select-String -Path $hosts -Pattern 'GFF-DEMO' -Quiet)
