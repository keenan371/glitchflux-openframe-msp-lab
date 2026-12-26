#!/bin/bash
# wait-ready.sh <vm> <user> <pwfile> [guest file]  - wait until the guest accepts commands and the file exists
export MSYS_NO_PATHCONV=1; VB="/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"; P=$(cygpath -ma "$3"); D=()
U=$2; [[ $U == *\\* ]] && { D=(--domain "${U%%\\*}"); U=${U#*\\}; }
for i in $(seq 1 ${WAIT_TRIES:-6}); do
  "$VB" list runningvms | grep -q "\"$1\"" || { echo "$1 is not running"; exit 2; }
  timeout 12 "$VB" guestcontrol "$1" --username "$U" "${D[@]}" --passwordfile "$P" stat "${4:-C:/GFF-Setup/ready.txt}" >/dev/null 2>&1 && { echo "$1 READY after about $((i*8))s"; exit 0; }
  sleep 8
done; echo "$1 not ready yet"; exit 1
