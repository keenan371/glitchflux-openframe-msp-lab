# Run on GFF-SRV-01. Read only. Before and after check for the patching and handover episodes.
$ErrorActionPreference='SilentlyContinue'
function Row($n,$v){ "  {0,-28} {1}" -f $n,$v }
"`n  GFF-SRV-01 HEALTH  $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
$os=Get-CimInstance Win32_OperatingSystem; Row 'Windows build' "$($os.Caption) $($os.Version).$((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR)"
Row 'Last restart' $os.LastBootUpTime
foreach($s in 'NTDS','DNS','Netlogon','LanmanServer','Spooler','W32Time'){ $x=Get-Service $s; Row "Service $s" "$($x.Status), $($x.StartType)" }
Row 'Firewall profiles on' ((Get-NetFirewallProfile | Where-Object Enabled | ForEach-Object Name) -join ', ')
$d=Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"; Row 'Drive C free' ("{0:N1} of {1:N1} GB" -f ($d.FreeSpace/1GB),($d.Size/1GB))
$b=Get-Command Get-BitLockerVolume; Row 'Drive C encryption' $(if($b){(Get-BitLockerVolume C:).ProtectionStatus}else{'BitLocker feature not installed'})
Row 'Restart waiting' ((Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') -or (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending'))
Row 'Production share' $(if(Get-SmbShare Production){"online, $(@(Get-ChildItem C:\GFF-Data\Production -Directory).Count) folders"}else{'MISSING'})
Row 'Installed updates' ((Get-HotFix | Sort-Object InstalledOn | ForEach-Object HotFixID) -join ', ')
''
