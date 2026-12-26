#!/bin/bash
# Read-only fingerprint of the pre-existing lab VMs: state, snapshots, NICs, and disk/saved-state size + mtime.
VB="/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
for v in BHC-KALI-OFFSEC BHC-OT-SERVER BHC-WIN11-PRINTLAB; do
  echo "== $v"
  "$VB" showvminfo "$v" --machinereadable | tr -d '\r' | grep -E '^(memory|cpus|VMState=|VMStateChangeTime|nic[1-4]|intnet|SnapshotName|SnapshotUUID|CurrentSnapshot|"SATA-0-0")' | sort
done
find /c/VirtualMachines/BHC-KALI-OFFSEC /c/VirtualMachines/BHC-OT-SERVER "/c/Users/$USERNAME/VirtualBox VMs/BHC-WIN11-PRINTLAB" \( -name '*.vdi' -o -name '*.sav' \) -printf '%s %TY-%Tm-%Td %TH:%TM %p\n' | sort -k4
