# Run on GFF-CAD-01. Proves network, domain, isolation and folder permissions with a real staff login.
param([string]$PwFile='C:\GFF-Setup\staff-users.txt')
function T($n,$ok){"{0}  {1}" -f $(if($ok){'PASS'}else{'FAIL'}),$n}
function Tcp($h,$p){$c=New-Object Net.Sockets.TcpClient; try{$c.ConnectAsync($h,$p).Wait(3000) -and $c.Connected}catch{$false}finally{$c.Dispose()}}
"GlitchFlux acceptance test  $env:COMPUTERNAME  $(Get-Date -Format s)"
$cs=Get-CimInstance Win32_ComputerSystem
T "joined to glitchflux.test" ($cs.PartOfDomain -and $cs.Domain -eq 'glitchflux.test')
T "server reachable on plant network (SMB 445)" (Tcp 10.77.50.10 445)
T "domain secure channel" (Test-ComputerSecureChannel)
T "OpenFrame tenant reachable on 443" (Tcp 'bluehippocyber.openframe.ai' 443)
foreach($h in '192.168.56.1','192.168.77.1','192.168.67.1'){T "isolation: laptop address $h blocked (445)" (-not (Tcp $h 445))}
T "isolation: OT lab address 10.77.40.10 blocked (22)" (-not (Tcp 10.77.40.10 22))
$pw=(Get-Content $PwFile -Raw).Trim(); Remove-Item $PwFile -Force
function Share($u,$folder,$write){
 & net use \\10.77.50.10\Production /delete /y 2>$null | Out-Null
 & net use \\10.77.50.10\Production $pw /user:GLITCHFLUX\$u 2>$null | Out-Null
 $r=$false; try{ if($write){$f="\\10.77.50.10\Production\$folder\_test.tmp"; 'x'|Set-Content $f -ErrorAction Stop; Remove-Item $f; $r=$true}else{Get-ChildItem "\\10.77.50.10\Production\$folder" -ErrorAction Stop|Out-Null;$r=$true}}catch{}
 & net use \\10.77.50.10\Production /delete /y 2>$null | Out-Null; $r }
T "CAD lead dokafor can write 01_Drawings" (Share 'dokafor' '01_Drawings' $true)
T "machinist jpruitt can read 01_Drawings" (Share 'jpruitt' '01_Drawings' $false)
T "machinist jpruitt cannot write 01_Drawings" (-not (Share 'jpruitt' '01_Drawings' $true))
T "machinist jpruitt cannot open 08_Office_Private" (-not (Share 'jpruitt' '08_Office_Private' $false))
T "accounting gtillery can write 08_Office_Private" (Share 'gtillery' '08_Office_Private' $true)
