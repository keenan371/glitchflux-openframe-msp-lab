# GFF-CAD-01: name NICs, set plant IP, use the lab domain controller for DNS, block other private networks
$ErrorActionPreference='Stop'
Set-TimeZone 'Eastern Standard Time'
$wan=Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -like '10.0.2.*' | Select-Object -First 1
$wanA=Get-NetAdapter -InterfaceIndex $wan.InterfaceIndex; $lanA=Get-NetAdapter | Where-Object ifIndex -ne $wan.InterfaceIndex | Select-Object -First 1
if($wanA.Name -ne 'WAN-NAT'){Rename-NetAdapter -Name $wanA.Name -NewName 'WAN-NAT'}
if($lanA.Name -ne 'PLANT-LAN'){Rename-NetAdapter -Name $lanA.Name -NewName 'PLANT-LAN'}
Set-NetIPInterface -InterfaceAlias 'PLANT-LAN' -Dhcp Disabled
if(-not (Get-NetIPAddress -IPAddress 10.77.50.20 -ErrorAction SilentlyContinue)){New-NetIPAddress -InterfaceAlias 'PLANT-LAN' -IPAddress 10.77.50.20 -PrefixLength 24 | Out-Null}
Set-DnsClientServerAddress -InterfaceAlias 'PLANT-LAN' -ServerAddresses 10.77.50.10
# NAT can hand out the home router as DNS, which the block rule below stops. Use VirtualBox's own resolver.
Set-DnsClientServerAddress -InterfaceAlias 'WAN-NAT' -ServerAddresses 10.0.2.3
# Only lab-domain names go to the domain controller, so internet DNS (and the agent) still works if the server is off
if(-not (Get-DnsClientNrptRule | Where-Object Namespace -contains '.glitchflux.test')){Add-DnsClientNrptRule -Namespace '.glitchflux.test' -NameServers 10.77.50.10}
Set-DnsClient -InterfaceAlias 'WAN-NAT' -RegisterThisConnectionsAddress $false
Disable-NetAdapterBinding -Name 'WAN-NAT' -ComponentID ms_server,ms_tcpip6
if(-not (Get-NetFirewallRule -DisplayName 'GFF block other private networks' -ErrorAction SilentlyContinue)){
 New-NetFirewallRule -DisplayName 'GFF block other private networks' -Direction Outbound -Action Block -Profile Any -RemoteAddress @('10.0.0.0-10.0.1.255','10.0.2.4-10.77.49.255','10.77.51.0-10.255.255.255','172.16.0.0/12','192.168.0.0/16') | Out-Null }
Get-NetIPAddress -AddressFamily IPv4 | Format-Table InterfaceAlias,IPAddress,PrefixLength
"Internet DNS: " + [bool](Resolve-DnsName bluehippocyber.openframe.ai -Type A -ErrorAction SilentlyContinue)
"Domain DNS (needs GFF-SRV-01 on): " + [bool](Resolve-DnsName glitchflux.test -Type A -ErrorAction SilentlyContinue)
