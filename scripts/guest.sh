#!/bin/bash
# Guest helper. Passwords are read from files by VBoxManage and never shown.
# guest.sh run <vm> <user> <pwfile> <script.ps1> | guest.sh start ... (detached, logs in guest) | guest.sh log <vm> <user> <pwfile> <script name>
# guest.sh put <vm> <user> <pwfile> <file>...
export MSYS_NO_PATHCONV=1; VB="/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
C=$1 VM=$2 U=$3 P=$(cygpath -ma "$4"); shift 4; A=(--username "$U" --passwordfile "$P")
[[ $U == *\\* ]] && A=(--username "${U#*\\}" --domain "${U%%\\*}" --passwordfile "$P")
PS="C:/Windows/System32/WindowsPowerShell/v1.0/powershell.exe"
if [ $C = log ]; then "$VB" guestcontrol "$VM" "${A[@]}" run --exe "$PS" --timeout 25000 --wait-stdout -- -NoProfile -Command "Get-Content C:/GFF-Setup/$1.log -Tail 15 -ErrorAction SilentlyContinue"; exit; fi
for f in "$@"; do "$VB" guestcontrol "$VM" "${A[@]}" copyto --target-directory "C:/GFF-Setup/" "$(cygpath -ma "$f")" || exit 1; done
[ $C = put ] && exit 0
N=$(basename "$1")
if [ $C = start ]; then "$VB" guestcontrol "$VM" "${A[@]}" start --exe "$PS" -- -NoProfile -ExecutionPolicy Bypass -Command "& { try { & C:/GFF-Setup/$N; 'DONE-OK' } catch { 'DONE-ERROR: ' + \$_ } } *> C:/GFF-Setup/$N.log"; exit; fi
 "$VB" guestcontrol "$VM" "${A[@]}" run --exe "C:/Windows/System32/WindowsPowerShell/v1.0/powershell.exe" --timeout 1500000 --wait-stdout --wait-stderr -- -NoProfile -ExecutionPolicy Bypass -File "C:/GFF-Setup/$(basename "$1")"
