# Departments, staff, groups, production folders and sample files. All people and jobs are fictional.
$ErrorActionPreference='Stop'; Import-Module ActiveDirectory
# Directory services can take a few minutes after boot
for($i=0;$i -lt 30;$i++){try{Get-ADDomain | Out-Null;break}catch{Start-Sleep 10}}
$dn='DC=glitchflux,DC=test'; $root="OU=GlitchFlux,$dn"; $s='C:\GFF-Setup'
Set-DnsServerForwarder -IPAddress 10.0.2.3
function OU($n,$p){ if(-not (Get-ADOrganizationalUnit -Filter "Name -eq '$n'" -SearchBase $p -SearchScope OneLevel -ErrorAction SilentlyContinue)){New-ADOrganizationalUnit -Name $n -Path $p -ProtectedFromAccidentalDeletion $false} }
OU 'GlitchFlux' $dn; 'Staff','Groups','Workstations','Servers' | ForEach-Object { OU $_ $root }
$pw=(Get-Content "$s\staff-users.txt" -Raw).Trim() | ConvertTo-SecureString -AsPlainText -Force
$users=Import-Csv "$s\users.csv"
foreach($d in ($users.Department | Sort-Object -Unique)){ OU $d "OU=Staff,$root"
 if(-not (Get-ADGroup -Filter "Name -eq 'GFF-$d'")){New-ADGroup -Name "GFF-$d" -GroupScope Global -Path "OU=Groups,$root" -Description "$d department"} }
foreach($u in $users){ if(-not (Get-ADUser -Filter "SamAccountName -eq '$($u.Sam)'")){
 New-ADUser -Name "$($u.First) $($u.Last)" -GivenName $u.First -Surname $u.Last -DisplayName "$($u.First) $($u.Last)" -SamAccountName $u.Sam -UserPrincipalName "$($u.Sam)@glitchflux.test" -Department $u.Department -Title $u.Title -Company 'GlitchFlux Fabrication' -Path "OU=$($u.Department),OU=Staff,$root" -AccountPassword $pw -Enabled $true -PasswordNeverExpires $true }
 Add-ADGroupMember "GFF-$($u.Department)" $u.Sam }
Remove-Item "$s\staff-users.txt" -Force
$base='C:\GFF-Data\Production'; New-Item -ItemType Directory -Force $base | Out-Null
& icacls $base /inheritance:r /grant 'SYSTEM:(OI)(CI)F' 'BUILTIN\Administrators:(OI)(CI)F' 'GLITCHFLUX\Domain Users:(RX)' | Out-Null
foreach($f in Import-Csv "$s\shares.csv"){ $p=Join-Path $base $f.Folder; New-Item -ItemType Directory -Force $p | Out-Null
 $g=@(); foreach($m in $f.Modify -split ';'){if($m){$g+="GLITCHFLUX\GFF-${m}:(OI)(CI)M"}}; foreach($r in $f.Read -split ';'){if($r){$g+="GLITCHFLUX\GFF-${r}:(OI)(CI)RX"}}
 & icacls $p /inheritance:r /grant 'SYSTEM:(OI)(CI)F' 'BUILTIN\Administrators:(OI)(CI)F' $g | Out-Null }
if(-not (Get-SmbShare -Name Production -ErrorAction SilentlyContinue)){New-SmbShare -Name Production -Path $base -ChangeAccess 'GLITCHFLUX\Domain Users' -FullAccess 'BUILTIN\Administrators' -FolderEnumerationMode AccessBased | Out-Null}
$h='SAMPLE DATA - fictional company, training lab only'
Set-Content "$base\01_Drawings\GFF-1042_Conveyor-Bracket_revC.txt" "$h`r`nPart GFF-1042 rev C | A36 plate 0.250 in | 4 holes 0.531 dia | tolerance +/-0.010"
Set-Content "$base\01_Drawings\GFF-1077_Guard-Panel_revA.txt" "$h`r`nPart GFF-1077 rev A | 14 ga CRS | 2 bends 90 deg | powder coat safety yellow"
Set-Content "$base\02_CNC_Programs\O1042_bracket.nc" "%`r`nO1042 (SAMPLE - DO NOT RUN ON A REAL MACHINE)`r`nG20 G90 G54`r`nM30`r`n%"
Set-Content "$base\03_Work_Orders\open-work-orders.csv" "WO,Part,Qty,Customer,Due,Status`r`nWO-26118,GFF-1042,240,Sample Customer A,2027-01-08,In production`r`nWO-26121,GFF-1077,60,Sample Customer B,2027-01-12,Waiting on material`r`nWO-26125,GFF-1103,18,Sample Customer C,2027-01-15,Quality hold"
Set-Content "$base\04_Quality\inspection-log.csv" "Date,WO,Part,Checked,Rejected,Inspector`r`n2026-12-21,WO-26118,GFF-1042,40,1,cnakano`r`n2026-12-22,WO-26125,GFF-1103,18,3,cnakano"
Set-Content "$base\05_Maintenance\preventive-maintenance.csv" "Asset,Task,Interval,Last done,Next due`r`nLaser-01,Clean optics,Weekly,2026-12-18,2026-12-25`r`nBrake-02,Check hydraulic level,Monthly,2026-12-01,2027-01-01`r`nComp-01,Drain condensate,Daily,2026-12-24,2026-12-25"
Set-Content "$base\06_Safety\lockout-tagout-summary.txt" "$h`r`nIsolate, lock, tag, release stored energy, try to start, then work."
Set-Content "$base\07_Shipping\outbound-schedule.csv" "Date,WO,Carrier,Pallets`r`n2027-01-08,WO-26118,Sample Freight,3"
Set-Content "$base\08_Office_Private\README.txt" "$h`r`nOnly Office and Management can open this folder."
"users: $((Get-ADUser -SearchBase "OU=Staff,$root" -Filter *).Count)  groups: $((Get-ADGroup -SearchBase "OU=Groups,$root" -Filter *).Count)  folders: $((Get-ChildItem $base -Directory).Count)  files: $((Get-ChildItem $base -File -Recurse).Count)"
