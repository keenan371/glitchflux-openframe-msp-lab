# GlitchFlux Fabrication: MSP deployment lab with OpenFrame

A small fabrication shop, built from nothing in VirtualBox and set up the way a managed service provider would run it: a domain, departments, controlled production folders, an isolated plant network, and a remote management platform.

**GlitchFlux is fictional.** Every person, part number and work order is sample data. No client or production system is involved.

## Status
See [docs/STATUS.md](docs/STATUS.md). It lists what was tested, what was not, and what is blocked.

## Environment
| Machine | Role | OS | RAM | Plant IP |
|---|---|---|---|---|
| GFF-SRV-01 | Domain controller, DNS, file server | Windows Server 2022 Standard (evaluation) | 2 GB | 10.77.50.10 |
| GFF-CAD-01 | Engineering workstation | Windows 11 Enterprise LTSC (evaluation) | 2 GB (4 GB if the host has room) | 10.77.50.20 |

```mermaid
flowchart LR
  subgraph plant["GFF-PLANT-LAN, internal only, 10.77.50.0/24"]
    SRV["GFF-SRV-01<br/>domain, DNS, files"] --- CAD["GFF-CAD-01<br/>CAD workstation"]
  end
  SRV -->|"NAT, outbound only"| NET(("Internet"))
  CAD -->|"NAT, outbound only"| NET
  NET --> OF["OpenFrame tenant"]
```

Each VM has two network cards. The plant network has no gateway. The NAT card carries outbound traffic for the management agent, and a Windows firewall rule blocks every other private address range so the VMs cannot reach the host's networks or other labs. A second rule blocks TCP to 10.0.2.2, the address VirtualBox uses for the host itself.

![Server Manager on GFF-SRV-01 with the domain and DNS roles healthy](evidence/screenshots/01-server-manager-domain-and-dns.png)

## The company
14 staff in 7 departments, one security group per department, and 8 production folders with different rights per department. Example: engineers can edit drawings, machinists can only read them, and only the office and management can open the private folder. The lists are in [data/](data/).

## Rebuild it
1. `python scripts/01-new-lab-credentials.py <private folder>` makes random passwords outside the repo.
2. `scripts/02-build-vm.sh server <private folder>`, then `workstation`. Detach the install disc before the first restart after Setup, or Windows may reinstall itself.
3. Scripts `10` to `14` set up and check the server. `20`, `14` and `21` set up the workstation. Turn off "Localhost Reachable" on each VM's NAT card (`VBoxManage modifyvm <vm> --nat-localhostreachable1=off`).
4. `41-server-isolation-test.ps1` checks the server's isolation. `40-acceptance-test.ps1`, run on the workstation, checks the network, domain, isolation and folder rights.
5. `30-enroll-from-clipboard.ps1` runs a fresh OpenFrame install command inside one VM without printing or saving it.

## What was shown working
| Job | Proof |
|---|---|
| Print service fixed remotely, ticket closed | [screenshot](evidence/screenshots/13-spooler-fixed.png) |
| New hire gets only the right folders, 10 of 10 checks | [screenshot](evidence/screenshots/18-new-hire-access-test.png) |
| Departing worker locked out, 6 of 6 checks | [screenshot](evidence/screenshots/21-offboarding-proof.png) |
| Monitoring caught a real mistake in this build | [screenshot](evidence/screenshots/28-real-incident-details.png) |
| Employee asks for help and gets fixed remotely | [screenshot](evidence/screenshots/51-employee-sees-resolved.png) |
| Employee can't open the admin tools | [screenshot](evidence/screenshots/52-employee-blocked-from-admin.png) |

Most faults were set up on purpose. Updates were planned, not installed: [docs/MAINTENANCE_PLAN.md](docs/MAINTENANCE_PLAN.md). This lab has no PLC, HMI or machine controls.

## Demos
[docs/DEMO_RUNBOOK.md](docs/DEMO_RUNBOOK.md) covers RMM, service desk, patching and remote support, with faults that can be switched on and off.

## Problems solved along the way
[docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)
