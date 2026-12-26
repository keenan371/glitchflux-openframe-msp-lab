function Tcp($h,$p){$c=New-Object Net.Sockets.TcpClient; try{$c.ConnectAsync($h,$p).Wait(3000) -and $c.Connected}catch{$false}finally{$c.Dispose()}}
function T($n,$ok){"{0}  {1}" -f $(if($ok){'PASS'}else{'FAIL'}),$n}
"Server isolation test  $env:COMPUTERNAME  $(Get-Date -Format s)"
T 'OpenFrame tenant reachable on 443' (Tcp 'bluehippocyber.openframe.ai' 443)
foreach($h in '192.168.56.1','192.168.77.1','192.168.67.1'){T "laptop address $h blocked (445)" (-not (Tcp $h 445))}
T 'laptop via NAT address 10.0.2.2 blocked (445)' (-not (Tcp '10.0.2.2' 445))
T 'laptop Ollama via 10.0.2.2 blocked (11434)' (-not (Tcp '10.0.2.2' 11434))
T 'OT lab address 10.77.40.10 blocked (22)' (-not (Tcp '10.77.40.10' 22))
# Control: without the firewall rule, is the laptop reachable? Shows the block tests mean something.
Disable-NetFirewallRule -DisplayName 'GFF block other private networks'
$r=Tcp '192.168.56.1' 445; Enable-NetFirewallRule -DisplayName 'GFF block other private networks'
"INFO  control: laptop 192.168.56.1:445 reachable with the rule off = $r"
T 'block rule is back on' ((Get-NetFirewallRule -DisplayName 'GFF block other private networks').Enabled -eq 'True')
