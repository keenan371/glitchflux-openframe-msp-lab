#!/bin/bash
# Build one GlitchFlux VM unattended. Usage: 02-build-vm.sh server|workstation <private_cred_dir>
# Evaluation ISOs have no product key; VirtualBox writes an empty one and Setup stops with
# "cannot find the Microsoft Software License Terms". We use a template copy without that block.
# Guest tools only answer after one restart, so the post-install step ends with a reboot.
# NIC1 = NAT (outbound only, for the OpenFrame agent). NIC2 = internal network GFF-PLANT-LAN.
set -euo pipefail
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL="*"  # stop Git Bash rewriting /GlitchFlux
VB="/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
ROLE=$1; CRED=$(cygpath -m "$2"); ROOT="C:/VirtualMachines"; DL="C:/Users/$USERNAME/Downloads"
case $ROLE in
  server) VM=GFF-SRV-01; OST=Windows2022_64; RAM=2048; DISK=61440; IDX=2; ISO="$DL/SERVER_EVAL_x64FRE_en-us.iso";;
  workstation) VM=GFF-CAD-01; OST=Windows11_64; RAM=${GFF_BUILD_RAM:-4096}; DISK=65536; IDX=1; ISO="$DL/26100.1742.240906-0331.ge_release_svc_refresh_CLIENT_LTSC_EVAL_x64FRE_en-us.iso";;
  *) echo "server|workstation"; exit 1;;
esac
if "$VB" showvminfo "$VM" >/dev/null 2>&1; then
  [ "${3:-}" = --retry-install ] || { echo "$VM already exists, stopping"; exit 1; }
else
"$VB" createvm --name "$VM" --ostype $OST --basefolder "$ROOT" --groups "/GlitchFlux" --default --register
"$VB" modifyvm "$VM" --memory $RAM --cpus 2 --vram 64 --firmware efi --audio-enabled off --clipboard-mode disabled --drag-and-drop disabled \
  --nic1 nat --nat-localhostreachable1=off --nat-dns-host-resolver1=on --nic2 intnet --intnet2 GFF-PLANT-LAN --cableconnected2 on \
  --description "GlitchFlux Fabrication (fictional) OpenFrame MSP lab. Test data only."
[ $ROLE = workstation ] && "$VB" modifyvm "$VM" --tpm-type 2.0
"$VB" createmedium disk --filename "$ROOT/GlitchFlux/$VM/$VM.vdi" --size $DISK --variant Standard
CTL=$("$VB" showvminfo "$VM" --machinereadable | tr -d '\r' | sed -n 's/^storagecontrollername0="\(.*\)"/\1/p')
"$VB" storageattach "$VM" --storagectl "$CTL" --port 0 --device 0 --type hdd --nonrotational on --medium "$ROOT/GlitchFlux/$VM/$VM.vdi"
fi
TPL="$ROOT/GlitchFlux/$VM/eval-unattended.xml"
sed '/<ProductKey>/,/<\/ProductKey>/d' "/c/Program Files/Oracle/VirtualBox/UnattendedTemplates/win_nt6_unattended.xml" > "$TPL"
! grep -q PRODUCT_KEY "$TPL"
"$VB" unattended install "$VM" --iso="$ISO" --image-index=$IDX --script-template="$TPL" --user=labadmin --full-user-name="Lab Admin" \
  --user-password-file="$CRED/labadmin.txt" --admin-password-file="$CRED/administrator.txt" \
  --hostname="$VM.glitchflux.test" --locale=en_US --country=US --time-zone=UTC --install-additions \
  --post-install-command='cmd /c net user Administrator /active:yes & powershell -NoProfile -Command "New-Item -ItemType Directory -Force C:\GFF-Setup; Set-Content C:\GFF-Setup\ready.txt ok; shutdown /r /t 20"' \
  --start-vm=headless | grep -viE "password"
