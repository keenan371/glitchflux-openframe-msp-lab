# Serve DNS on the plant address only, then report what was actually created
& dnscmd /resetlistenaddresses 10.77.50.10 | Select-Object -Last 1
Set-DnsClientServerAddress -InterfaceAlias 'PLANT-LAN' -ServerAddresses 10.77.50.10
Restart-Service DNS -WarningAction SilentlyContinue; Start-Sleep 4; & ipconfig /registerdns | Out-Null
# Drop any NAT address that was registered before, so clients only ever get the plant address
Get-DnsServerResourceRecord -ZoneName glitchflux.test -RRType A -ErrorAction SilentlyContinue | Where-Object {$_.RecordData.IPv4Address -like '10.0.2.*'} | Remove-DnsServerResourceRecord -ZoneName glitchflux.test -Force
"DNS records: " + ((Get-DnsServerResourceRecord -ZoneName glitchflux.test -RRType A | ForEach-Object {"$($_.HostName)=$($_.RecordData.IPv4Address)"}) -join ', ')
"Internet DNS: " + [bool](Resolve-DnsName bluehippocyber.openframe.ai -Type A -ErrorAction SilentlyContinue)
Get-ADUser -SearchBase 'OU=Staff,OU=GlitchFlux,DC=glitchflux,DC=test' -Filter * -Properties Department | Group-Object Department | Sort-Object Name | ForEach-Object {"  $($_.Name): $($_.Count)"}
"Share: " + (Get-SmbShare Production -ErrorAction SilentlyContinue).Path
Get-ChildItem C:\GFF-Data\Production | ForEach-Object {"  $($_.Name): $((Get-ChildItem $_.FullName).Count) file(s)"}
"Leftover password files: " + (Get-ChildItem C:\GFF-Setup -Include dsrm.txt,staff-users.txt,administrator.txt -Recurse).Count
