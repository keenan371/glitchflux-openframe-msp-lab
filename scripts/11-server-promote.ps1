# Install AD DS + DNS and create the lab-only forest glitchflux.test
$ErrorActionPreference='Stop'
Install-WindowsFeature AD-Domain-Services,DNS,FS-FileServer -IncludeManagementTools | Format-List Success,RestartNeeded
$p=(Get-Content C:\GFF-Setup\dsrm.txt -Raw).Trim() | ConvertTo-SecureString -AsPlainText -Force
Install-ADDSForest -DomainName glitchflux.test -DomainNetbiosName GLITCHFLUX -InstallDns -SafeModeAdministratorPassword $p -NoRebootOnCompletion -Force -WarningAction SilentlyContinue | Format-List Status,Message
Remove-Item C:\GFF-Setup\dsrm.txt -Force
shutdown /r /t 20  # finish the promotion; remote logins stay down until this restart
