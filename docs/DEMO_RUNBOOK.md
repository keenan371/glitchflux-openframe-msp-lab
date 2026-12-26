# GlitchFlux demo runbook

Fictional company, sample data, lab VMs only. OpenFrame menu names come from its public guides (checked 2026-12-25). Confirm them on screen the first time through.

## Before any demo
1. Close heavy apps. The two VMs use 6 GB of RAM together, and the laptop needs about 7 GB free before you start both.
2. Start `GFF-SRV-01`, wait for the sign-in screen, then start `GFF-CAD-01`.
3. In OpenFrame, open Assets > Devices and check both show **Online** under GlitchFlux Fabrication (Test).
4. Take a snapshot if you plan to patch or change anything.

## Demo 1: RMM
1. Open Assets > Devices > GFF-CAD-01. Show hardware, OS, software and logs.
2. Break it: run `C:\GFF-Setup\50-demo-fault.ps1 -Fault Firewall` through the remote shell.
3. Show the check or incident that reports it. If none has appeared yet, show the firewall state in the remote shell instead. Don't claim an alert that didn't fire.
4. Fix it: run the same script with `-Fault Reset`.

## Demo 2: PSA (service desk)
1. Create ticket 1 from `data/demo-tickets.csv`, linked to GFF-CAD-01.
2. Break it with `-Fault Spooler`, then show printing is down.
3. Fix it, add a note on what was wrong and what you did, log the time, resolve the ticket.

## Demo 3: Patch management
1. Snapshot both VMs.
2. Open the Windows updates view for GFF-CAD-01 and show what is missing.
3. Install on the workstation first, restart, check it is back online.
4. Explain why the server goes last and needs an approved window: production files live there.

## Demo 4: Remote support
1. Break it with `-Fault ServerName`. The Production share stops opening by name.
2. Open ticket 2, start remote control from the device page, show the consent prompt.
3. Troubleshoot: ping the name, compare with `nslookup GFF-SRV-01.glitchflux.test`, find the bad hosts entry, remove it.
4. Open `\\GFF-SRV-01\Production\01_Drawings` to prove the fix.

## After
Run `-Fault Reset`, shut down GFF-CAD-01 first, then GFF-SRV-01. If a demo went wrong, restore the newest snapshot.

## Never show on screen
The Add Device page (it displays the live enrollment key), the vault folder, or your real desktop notifications.
