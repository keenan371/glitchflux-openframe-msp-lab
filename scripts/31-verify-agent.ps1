# Read-only check for OpenFrame components. Prints no keys.
"Computer: $env:COMPUTERNAME  $(Get-Date -Format s)"
$svc=Get-CimInstance Win32_Service | Where-Object {$_.Name -match 'openframe|mesh|tactical|orbit|fleet'}
if($svc){$svc | Format-Table Name,State,StartMode -AutoSize}else{'OpenFrame services: NONE FOUND (not enrolled)'}
'C:\Program Files\OpenFrame','C:\ProgramData\OpenFrame','C:\Program Files\Orbit','C:\Program Files\Mesh Agent' | ForEach-Object {"{0,-34} {1}" -f $_,(Test-Path $_)}
$t=Test-NetConnection bluehippocyber.openframe.ai -Port 443 -WarningAction SilentlyContinue
"Tenant reachable on 443: $($t.TcpTestSucceeded)"
