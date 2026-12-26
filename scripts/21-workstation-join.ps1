$ErrorActionPreference='Stop'
$p=(Get-Content C:\GFF-Setup\administrator.txt -Raw).Trim() | ConvertTo-SecureString -AsPlainText -Force
Remove-Item C:\GFF-Setup\administrator.txt -Force
$c=New-Object pscredential('GLITCHFLUX\Administrator',$p)
Add-Computer -DomainName glitchflux.test -OUPath 'OU=Workstations,OU=GlitchFlux,DC=glitchflux,DC=test' -Credential $c -Force
"join requested, reboot needed"
