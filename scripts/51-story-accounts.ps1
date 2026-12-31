# Run on GFF-SRV-01. New Hire and Last Day demos. Fictional people, disposable accounts, no passwords shown.
#   -Step Hire       create the new hire with the same groups as the person in -Like
#   -Step TestHire   sign in as the new hire and prove what opens and what does not
#   -Step Temp       create the temp worker who is about to leave
#   -Step Offboard   prove access works, cut it off, prove it is gone
#   -Step Status     show both accounts
#   -Step Reset      delete the two disposable accounts (never touches the 14 staff)
param([Parameter(Mandatory)][ValidateSet('Hire','TestHire','Temp','Offboard','Status','Reset')][string]$Step,[string]$Like='rcastellano')
$ErrorActionPreference='Stop'; Import-Module ActiveDirectory
$root='OU=GlitchFlux,DC=glitchflux,DC=test'; $srv='10.77.50.10'; $share="\\$srv\Production"; $tag='LAB DISPOSABLE - story account, not baseline staff'
$hire='rcalloway'; $temp='wtanaka'
if(-not ('Gff.Logon' -as [type])){Add-Type -Namespace Gff -Name Logon -MemberDefinition '[DllImport("advapi32.dll",SetLastError=true,CharSet=CharSet.Unicode)] public static extern bool LogonUser(string u,string d,string p,int t,int r,out IntPtr h);'}
function Say($ok,$t){ $w=if($ok){'PASS'}else{'FAIL'}; Write-Host ("  {0}  {1}" -f $w,$t) -ForegroundColor $(if($ok){'Green'}else{'Red'}) }
function NewPw { $b=New-Object byte[] 24; $r=[Security.Cryptography.RandomNumberGenerator]::Create(); $r.GetBytes($b); 'Gf1!'+[Convert]::ToBase64String($b) }
function SetPw($u,$p){ Set-ADAccountPassword $u -Reset -NewPassword (ConvertTo-SecureString $p -AsPlainText -Force) }
function Cred($u,$p){ New-Object Management.Automation.PSCredential("GLITCHFLUX\$u",(ConvertTo-SecureString $p -AsPlainText -Force)) }
# Returns Ok, Code (1331 = account disabled, 1326 = wrong user or password) and Admin
function SignIn($u,$p){ $h=[IntPtr]::Zero; $ok=[Gff.Logon]::LogonUser($u,'GLITCHFLUX',$p,3,0,[ref]$h); $c=[Runtime.InteropServices.Marshal]::GetLastWin32Error()
 $a=$null; if($ok){$c=0; $a=(New-Object Security.Principal.WindowsPrincipal(New-Object Security.Principal.WindowsIdentity($h))).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)}
 [pscustomobject]@{Ok=$ok;Code=$c;Admin=$a} }
# Both return OK, DENIED (Windows said access denied) or the real error. BLOCKED only passes on DENIED.
function Why($e){ $x=$e.Exception; while($x.InnerException){$x=$x.InnerException}; if($x -is [UnauthorizedAccessException]){'DENIED'}else{"ERROR: $($x.Message.Trim())"} }
function Read-As($path){ try{ [void][IO.Directory]::GetFileSystemEntries($path); 'OK' }catch{ Why $_ } }
function Open-File($path){ try{ [void][IO.File]::ReadAllText($path); 'OK' }catch{ Why $_ } }
function Write-As($path){ $f="$path\_access-test.tmp"; try{ [IO.File]::WriteAllText($f,'x'); [IO.File]::Delete($f); 'OK' }catch{ Why $_ } }
function Groups($u){ @(Get-ADPrincipalGroupMembership $u | Select-Object -ExpandProperty Name | Sort-Object) }
function Guard($u){ if((Get-ADUser $u -Properties Description).Description -notlike 'LAB DISPOSABLE*'){ throw "$u is not a disposable lab account. Stopped." } }
function Make($first,$last,$sam,$dept,$title){ if(Get-ADUser -Filter "SamAccountName -eq '$sam'"){ throw "$sam already exists. Run -Step Reset first." }
 New-ADUser -Name "$first $last" -GivenName $first -Surname $last -DisplayName "$first $last" -SamAccountName $sam -UserPrincipalName "$sam@glitchflux.test" -Department $dept -Title $title -Company 'GlitchFlux Fabrication' -Description $tag -Path "OU=$dept,OU=Staff,$root" -AccountPassword (ConvertTo-SecureString (NewPw) -AsPlainText -Force) -ChangePasswordAtLogon $true -Enabled $true }
switch($Step){
'Hire' {
 $m=Get-ADUser $Like -Properties Department
 Make 'Remy' 'Calloway' $hire $m.Department 'CAD Technician'
 # Copy department groups only. Admin groups are never copied from a coworker.
 Groups $Like | Where-Object { $_ -like 'GFF-*' } | ForEach-Object { Add-ADGroupMember $_ $hire }
 Write-Host "`n  NEW HIRE CREATED: Remy Calloway, CAD Technician"
 Write-Host "  Groups for ${Like}: $((Groups $Like) -join ', ')"
 Write-Host "  Groups for ${hire}: $((Groups $hire) -join ', ')"
 Say (-not (Compare-Object (Groups $Like) (Groups $hire))) 'Same groups as the coworker'
 Write-Host "  Must set a new password at first sign-in: yes`n" }
'TestHire' {
 Guard $hire; $p=NewPw; SetPw $hire $p; Set-ADUser $hire -ChangePasswordAtLogon $false
 try{
  $s=SignIn $hire $p; Write-Host "`n  SIGNED IN AS: Remy Calloway ($hire)"
  Say $s.Ok 'Can sign in'; Say ($s.Ok -and -not $s.Admin) 'Is not an administrator'
  New-PSDrive GFFH FileSystem $share -Credential (Cred $hire $p) | Out-Null
  Write-Host "  Folders Remy can see: $(([IO.Directory]::GetDirectories($share) | Split-Path -Leaf | Sort-Object) -join ', ')"
  Say ((Read-As "$share\01_Drawings") -eq 'OK') 'Opens 01_Drawings'; Say ((Write-As "$share\01_Drawings") -eq 'OK') 'Saves to 01_Drawings'
  Say ((Read-As "$share\02_CNC_Programs") -eq 'OK') 'Opens 02_CNC_Programs'
  Say ((Read-As "$share\03_Work_Orders") -eq 'OK') 'Opens 03_Work_Orders'; Say ((Write-As "$share\03_Work_Orders") -eq 'DENIED') 'BLOCKED from changing 03_Work_Orders'
  Say (-not ([IO.Directory]::GetDirectories($share) -like '*08_Office_Private')) '08_Office_Private is hidden from the list'
  Say ((Open-File "$share\08_Office_Private\README.txt") -eq 'DENIED') 'BLOCKED from opening a file in 08_Office_Private'; Write-Host ''
 } finally { Remove-PSDrive GFFH -Force -ErrorAction SilentlyContinue; SetPw $hire (NewPw); Set-ADUser $hire -ChangePasswordAtLogon $true } }
'Temp' { Make 'Wes' 'Tanaka' $temp 'Production' 'Temporary Press Brake Operator'; Add-ADGroupMember 'GFF-Production' $temp
 Write-Host "`n  TEMP WORKER READY: Wes Tanaka, groups: $((Groups $temp) -join ', ')`n" }
'Offboard' {
 Guard $temp; $p=NewPw; SetPw $temp $p; Set-ADUser $temp -ChangePasswordAtLogon $false
 try{
  Write-Host "`n  BEFORE: Wes Tanaka ($temp)"
  Say (SignIn $temp $p).Ok 'Can sign in'
  New-PSDrive GFFT FileSystem $share -Credential (Cred $temp $p) | Out-Null
  Say ((Read-As "$share\02_CNC_Programs") -eq 'OK') 'Opens 02_CNC_Programs'
  Write-Host "`n  ACTION: disable account, remove department groups"
  Disable-ADAccount $temp
  Groups $temp | Where-Object { $_ -like 'GFF-*' } | ForEach-Object { Remove-ADGroupMember $_ $temp -Confirm:$false }
  Set-ADUser $temp -Description "$tag | Offboarded $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
  Write-Host "`n  AFTER"
  $s=SignIn $temp $p; Say (-not $s.Ok -and $s.Code -eq 1331) "New sign-in refused, same password (Windows code $($s.Code): $((New-Object ComponentModel.Win32Exception $s.Code).Message))"
  $open=(Read-As "$share\02_CNC_Programs") -eq 'OK'; Write-Host "  NOTE  File session that was already open still works: $(if($open){'YES'}else{'no'})"
  $n=@(Get-SmbSession | Where-Object ClientUserName -like "*\$temp"); $n | Close-SmbSession -Force
  Write-Host "  ACTION: closed $($n.Count) open file session(s)"
  $r=Read-As "$share\02_CNC_Programs"; Say ($r -ne 'OK') "Open session is cut off too ($r)"
  Say (-not (Groups $temp | Where-Object { $_ -like 'GFF-*' })) 'No department groups left'
  Say (-not (Get-ADUser $temp).Enabled) 'Account kept but disabled, so the history stays'; Write-Host ''
 } finally { Remove-PSDrive GFFT -Force -ErrorAction SilentlyContinue; SetPw $temp (NewPw) } }
'Status' { foreach($u in $hire,$temp){ $a=Get-ADUser -Filter "SamAccountName -eq '$u'" -Properties Title,Description,whenCreated
  if($a){ "  $($a.Name) | $($a.Title) | Enabled: $($a.Enabled) | Groups: $((Groups $u) -join ', ') | $($a.Description)" } else { "  ${u}: not present" } }
  "  All accounts in Staff: $(@(Get-ADUser -SearchBase "OU=Staff,$root" -Filter *).Count) (14 baseline plus any story accounts)" }
'Reset' { foreach($u in $hire,$temp){ if(Get-ADUser -Filter "SamAccountName -eq '$u'"){ Guard $u; Remove-ADUser $u -Confirm:$false; "  removed $u" } }
  "  All accounts in Staff: $(@(Get-ADUser -SearchBase "OU=Staff,$root" -Filter *).Count)" }
}
