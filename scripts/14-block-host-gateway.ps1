# VirtualBox NAT maps 10.0.2.2 to the host's own loopback. Block TCP to it (DHCP uses UDP, so leases still renew).
if(-not (Get-NetFirewallRule -DisplayName 'GFF block VirtualBox host address' -ErrorAction SilentlyContinue)){
 New-NetFirewallRule -DisplayName 'GFF block VirtualBox host address' -Direction Outbound -Action Block -Profile Any -Protocol TCP -RemoteAddress 10.0.2.2 | Out-Null }
"rule enabled: " + (Get-NetFirewallRule -DisplayName 'GFF block VirtualBox host address').Enabled
