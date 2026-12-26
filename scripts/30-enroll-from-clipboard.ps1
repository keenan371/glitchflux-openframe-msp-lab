# Runs on the LAPTOP. Takes the OpenFrame Windows install command from the clipboard and runs it inside one lab VM.
# Never prints or keeps the command (it holds a live enrollment key). Never installs anything on the laptop.
param([Parameter(Mandatory)][ValidateSet('GFF-SRV-01','GFF-CAD-01')][string]$VM,[Parameter(Mandatory)][string]$CredDir)
$ErrorActionPreference='Stop'
$vb="$env:ProgramFiles\Oracle\VirtualBox\VBoxManage.exe"
$cmd=Get-Clipboard -Raw
if("$cmd" -notmatch 'bluehippocyber\.openframe\.ai' -or "$cmd" -notmatch '--initialKey' -or "$cmd" -notmatch 'platform=windows'){throw 'Clipboard does not hold the Windows install command. In OpenFrame: Assets > Devices > Add Device > pick GlitchFlux > Windows > Script > Copy Install Command.'}
if("$cmd" -match '<FRESH_'){throw 'That is the placeholder template from Notion. Copy a fresh command from OpenFrame.'}
if(-not ((& $vb list runningvms) -match "`"$VM`"")){throw "$VM is not running. Start it first."}
$auth=@('--username','Administrator','--passwordfile',(Join-Path $CredDir 'administrator.txt'))
if($VM -eq 'GFF-SRV-01'){$auth+=@('--domain','GLITCHFLUX')}
$tmp=Join-Path $env:TEMP ("gff-"+[guid]::NewGuid()+".ps1")
try{
 Set-Content -LiteralPath $tmp -Encoding UTF8 -Value ("Remove-Item -LiteralPath `$PSCommandPath -Force`r`n"+$cmd)
 & $vb guestcontrol $VM @auth copyto $tmp 'C:/GFF-Setup/enroll-once.ps1'
 if($LASTEXITCODE){throw 'Could not copy into the VM.'}
}finally{Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue; Set-Clipboard -Value ' '}
$ps='C:/Windows/System32/WindowsPowerShell/v1.0/powershell.exe'
& $vb guestcontrol $VM @auth run --exe $ps --timeout 900000 --wait-stdout --wait-stderr -- -NoProfile -ExecutionPolicy Bypass -File C:/GFF-Setup/enroll-once.ps1 | Out-Null
"Installer finished with exit code $LASTEXITCODE. Checking the agent..."
Start-Sleep 45
& $vb guestcontrol $VM @auth run --exe $ps --timeout 120000 --wait-stdout -- -NoProfile -ExecutionPolicy Bypass -File C:/GFF-Setup/31-verify-agent.ps1
