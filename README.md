<p align="center">
  <img src="media/art/00-banner.jpg" alt="Production Down. GlitchFlux Fabrication. Simulated industrial MSP lab by BlueHippoCyber." width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/tickets-6_of_6_resolved-F4511E?style=for-the-badge&labelColor=1A120C" alt="6 of 6 tickets resolved">
  <img src="https://img.shields.io/badge/new_hire_checks-10_of_10-A6E22E?style=for-the-badge&labelColor=1A120C" alt="New hire checks 10 of 10">
  <img src="https://img.shields.io/badge/offboarding_checks-6_of_6-A6E22E?style=for-the-badge&labelColor=1A120C" alt="Offboarding checks 6 of 6">
  <img src="https://img.shields.io/badge/proof-59_screenshots-F2E3C6?style=for-the-badge&labelColor=1A120C" alt="59 screenshots">
</p>

# GlitchFlux Fabrication: Production Down

**It's the last shift before New Year's. An order has to ship. The laser is ready, the operator is ready, and the paperwork won't print.**

This is one bad day at a fabrication shop, and how we get it moving again. Six problems, start to finish, with the screen recordings to back it up.

**You don't need to know anything about computers to follow along.** Look at the pictures, press play, and skip anything marked *technical detail*.

> **What's real and what isn't.** GlitchFlux is a fictional company, and the people and orders are sample data. The Windows domain, the CAD workstation, the tickets, the remote sessions and the fixes are real. Most faults were set up on purpose. One wasn't, and that's [Chapter 5](#chapter-5-monitoring-caught-us).

## What this looks like for your shop

| What you get | How it works |
|---|---|
| Less time standing around waiting on a computer | We connect remotely, so nobody waits on somebody to drive out |
| One place to ask for help | A help window right on the computer. Type what's wrong, get a person |
| People only see the files they need | Access is set by department, then tested |
| Somebody who left is really locked out | Shut off, disconnected, then we try to get back in |
| Problems found before they stop a job | Monitoring, plus a person who checks |

<p align="center">
  <a href="https://calendar.app.google/ikEVkrWRQRKCw77V7"><img src="https://img.shields.io/badge/SCHEDULE_A_CALL-F4511E?style=for-the-badge" alt="Schedule a call" height="42"></a>
  &nbsp;
  <a href="https://www.bluehippocyber.com"><img src="https://img.shields.io/badge/BLUEHIPPOCYBER.COM-2A1C12?style=for-the-badge" alt="bluehippocyber.com" height="42"></a>
  <br><sub>or text (863) 440-4145. No pressure either way.</sub>
</p>

## The story
| | Chapter | What you'll see |
|---|---|---|
| 1 | [Production Down](#chapter-1-production-down) | A stopped print service holds up a job |
| 2 | [The Firewall Check](#chapter-2-the-firewall-check) | Protection was off and nobody noticed |
| 3 | [The New Hire](#chapter-3-the-new-hire) | Ready on day one, with only the right folders |
| 4 | [The Last Day](#chapter-4-the-last-day) | Shutting off access, then proving it |
| 5 | [Monitoring Caught Us](#chapter-5-monitoring-caught-us) | A real mistake in our own build |
| 6 | [The Missing Drawings](#chapter-6-the-missing-drawings) | The whole thing from the employee's chair |
| | [Back in Production](#back-in-production) | The handover, and what's still open |

**For the technical side:** [how it's built](#how-its-built) · [problems we hit](#problems-we-hit-building-it) · [rebuild it](#rebuild-it) · [limits](#what-this-lab-does-not-show)

---

## Meet the shop

GlitchFlux builds custom PC enclosures. Laser cutting, press brakes, assembly, shipping. Fourteen people in seven departments.

| Who | Job | Their problem today |
|---|---|---|
| Tomas Berg | Shop Floor Supervisor | Can't print the job traveler |
| Priya Lindqvist | Operations Manager | Has a new hire starting Monday |
| Owen Brandt | HR Coordinator | Needs a temp worker's access shut off |
| Dale Okafor | CAD Lead | Can't open the drawings |
| Remy Calloway | New CAD Technician | Needs the drawings, and nothing private |
| Wes Tanaka | Temporary Press Brake Operator | It's their last day |

BlueHippoCyber is the OT/IT provider they call. That means the technology the shop floor depends on, not just the office computers. In this lab we used [OpenFrame](https://www.flamingo.run/) to see the machines, take the tickets, connect remotely and watch for trouble.

---

<img src="media/art/01-production-down.jpg" alt="Chapter 1. Production Down" width="100%">

## Chapter 1: Production Down

**Ticket 1.** *"Nothing comes out when I print the traveler for WO-26118. The laser is waiting on it."*

**Why it matters.** The traveler is the paper that follows a job through the shop. No traveler, no job. The laser sits there and so does the operator.

**What we found.** The Windows print service on the server was stopped, and it was set to disabled, so a restart wouldn't have fixed it.

**What we did.** Connected remotely, set it back to automatic, started it, then checked it again.

[![Print service going from stopped to running](media/previews/01-production-down.gif)](media/videos/01-production-down.mp4)

<details>
<summary><i>Technical detail: the commands</i></summary>

```powershell
Set-Service Spooler -StartupType Automatic; Start-Service Spooler
Get-Service Spooler | Format-Table Name, Status, StartType
```

</details>

| | Status | Starts by itself |
|---|---|---|
| Before | Stopped | Disabled |
| After | **Running** | **Automatic** |

▶ [Watch the full video](media/videos/01-production-down.mp4) (1:06) · Screenshots: [the ticket](evidence/screenshots/10-ticket-opened.png) · [before](evidence/screenshots/12-spooler-stopped.png) · [after](evidence/screenshots/13-spooler-fixed.png) · [closed](evidence/screenshots/14-ticket-resolved.png)

**Straight up:** there's no printer in this lab. We proved the service is running, not that a page came out.

---

<img src="media/art/02-firewall-check.jpg" alt="Chapter 2. The Firewall Check" width="100%">

## Chapter 2: The Firewall Check

**Ticket 6.** A routine check on the CAD computer. Nobody called about this one.

**Why it matters.** Windows has three firewall settings: one for the company network, one for private networks and one for public ones. All three should be on. When one is off, nothing looks broken. People keep working, and that's why it gets missed.

**What we found.** The private one was off.

**What we did.** Turned it back on and checked all three again.

[![Firewall going from False to True](media/previews/02-firewall-check.gif)](media/videos/02-firewall-check.mp4)

<details>
<summary><i>Technical detail: the commands</i></summary>

```powershell
Get-NetFirewallProfile | Format-Table Name, Enabled
Set-NetFirewallProfile -Profile Private -Enabled True
```

</details>

| Setting | Before | After |
|---|---|---|
| Domain | True | True |
| Private | **False** | **True** |
| Public | True | True |

▶ [Watch the full video](media/videos/02-firewall-check.mp4) (2:45) · Screenshots: [the ticket](evidence/screenshots/55-firewall-ticket.png) · [off, then on](evidence/screenshots/56-firewall-off-then-on.png) · [closed](evidence/screenshots/57-firewall-resolved.png)

**Straight up:** no alert fired for this. A person checking is what found it.

---

<img src="media/art/03-new-hire.jpg" alt="Chapter 3. The New Hire" width="100%">

## Chapter 3: The New Hire

**Ticket 2.** Remy starts Monday as a CAD Technician. They need the drawings and CNC programs. They don't need the private office files.

**Why it matters.** It's faster to copy somebody else's login or just open up everything. Do that, and a new hire might be able to read payroll.

**What we did.** Created the account, put it in the Engineering group, and signed in as Remy to test it.

[![New hire account created and tested](media/previews/03-new-hire.gif)](media/videos/03-new-hire.mp4)

| Test, signed in as Remy | Result |
|---|---|
| Can sign in | Pass |
| Is not an administrator | Pass |
| Opens the drawings, and can save to them | Pass |
| Opens CNC programs | Pass |
| Opens work orders, but **can't change them** | Pass |
| **Can't see** the private office folder | Pass |
| **Can't open** a file inside it | Pass |
| Same groups as the coworker they were matched to | Pass |

**10 of 10 checks passed.** Remy also has to set a new password at first sign-in.

▶ [Watch the full video](media/videos/03-new-hire.mp4) (1:21) · Screenshots: [the ticket](evidence/screenshots/17-new-hire-ticket.png) · [the test](evidence/screenshots/18-new-hire-access-test.png) · [closed](evidence/screenshots/19-new-hire-resolved.png) · [Raw results](evidence/story-accounts-rehearsal.txt)

---

<img src="media/art/04-last-day.jpg" alt="Chapter 4. The Last Day" width="100%">

## Chapter 4: The Last Day

**Ticket 3.** Wes was a temp, and today is their last day. HR wants the access gone, and wants proof.

**Why it matters.** Old logins are an open door. "I disabled it" isn't proof.

**What we did.** Disabled the account, removed the department groups, then tried to get back in with the same password.

[![Offboarding test](media/previews/04-last-day.gif)](media/videos/04-last-day.mp4)

**The part that's easy to miss.** After the account was disabled, a file session that was already open **still worked**. We had to close that separately. If you only disable the login, somebody who's already connected can keep going.

| Check | Result |
|---|---|
| Before: could sign in and open files | Pass |
| After: same password, new sign-in | **Refused** (Windows code 1331) |
| After: the open file session | **Cut off** once we closed it |
| Department groups | None left |
| Account | Kept but disabled, so the history stays |

**6 of 6 checks passed.** This was tested on this one server. A real offboarding also covers email, cloud apps, phones, keys and vendor logins.

▶ [Watch the full video](media/videos/04-last-day.mp4) (0:58) · Screenshots: [the ticket](evidence/screenshots/20-last-day-ticket.png) · [the proof](evidence/screenshots/21-offboarding-proof.png) · [closed](evidence/screenshots/22-last-day-resolved.png)

---

<img src="media/art/05-monitoring-caught-us.jpg" alt="Chapter 5. Monitoring Caught Us" width="100%">

## Chapter 5: Monitoring Caught Us

**Ticket 4. This one was real.** Nobody staged it.

OpenFrame raised a **High** alert on our own server: *Signs in without a password.*

**Why it matters.** Anybody who turned that server on would land straight in the account. No password, no questions.

**What happened.** That was us. The setting was left on from when we built the lab.

**What we did.** Checked the server ourselves instead of just trusting the alert, turned it off, checked again, and wrote down whose fault it was.

[![Automatic sign-in going from 1 to 0](media/previews/05-monitoring-caught-us.gif)](media/videos/05-monitoring-caught-us.mp4)

| | Automatic sign-in |
|---|---|
| Before | `1` (on) |
| After | `0` (off) |

Later, OpenFrame ran its check again and closed the alert by itself.

▶ [Watch the full video](media/videos/05-monitoring-caught-us.mp4) (2:31) · Screenshots: [the alert](evidence/screenshots/28-real-incident-details.png) · [the fix](evidence/screenshots/29-auto-signin-fixed.png) · [ticket closed](evidence/screenshots/30-auto-signin-resolved.png) · [alert cleared](evidence/screenshots/54-auto-signin-alert-cleared.png)

---

<img src="media/art/06-missing-drawings.jpg" alt="Chapter 6. The Missing Drawings" width="100%">

## Chapter 6: The Missing Drawings

**Ticket 5.** This is what it looks like for the people on the floor.

Dale needs a drawing and the folder won't open. Dale doesn't hunt for a phone number. There's a help window right on the computer, and Dale types what's wrong.

[![Dale asks for help](media/previews/06a-employee-asks.gif)](media/videos/06-missing-drawings.mp4)

| Time | What happened |
|---|---|
| 6:34 PM | Dale describes the problem. A ticket opens by itself |
| | An AI assistant asks permission, then runs its checks |
| 6:37 PM | It gives Dale an answer. **The answer is wrong** |
| 6:39 PM | Dale asked for a person, and one joined |
| 6:47 PM | "It opened. I've got the drawing. Thank you!" |
| 6:49 PM | Ticket resolved |

**The AI missed the clue.** It saw the server's address as `10.77.50.99` and called it correct. Then it told Dale to go check the network cable. The real address is `10.77.50.10`. The computer had the wrong one saved, so it was knocking on the wrong door.

[![Finding and removing the wrong address](media/previews/06b-technician-fixes.gif)](media/videos/06-missing-drawings.mp4)

<details>
<summary><i>Technical detail: the commands</i></summary>

```powershell
Get-Content C:\Windows\System32\drivers\etc\hosts | Select-Object -Last 3   # found the bad line
(Get-Content $h) -notmatch '10.77.50.99' | Set-Content $h                   # took it out
ipconfig /flushdns
Test-NetConnection GFF-SRV-01 -Port 445                                     # TcpTestSucceeded : True
```

</details>

<table>
<tr>
<td width="50%"><img src="evidence/screenshots/40-assistant-missed-the-clue.png" alt="The assistant's wrong answer"><br><sub>The assistant calls the wrong address correct</sub></td>
<td width="50%"><img src="evidence/screenshots/51-employee-sees-resolved.png" alt="Dale sees the ticket resolved"><br><sub>What Dale sees when it's fixed</sub></td>
</tr>
</table>

**That's why there's a person behind it.** The assistant is set to its most restrictive mode, and it has to ask before it does anything.

**And Dale can't get into our side.** Opening the admin dashboard from Dale's computer just asks for a sign-in Dale doesn't have. [See it](evidence/screenshots/52-employee-blocked-from-admin.png).

▶ [Watch the full video](media/videos/06-missing-drawings.mp4) (7:03, waiting time cut) · Screenshots: [the error](evidence/screenshots/38-employee-drawings-wont-open.png) · [asks permission](evidence/screenshots/39-assistant-asks-permission.png) · [the cause](evidence/screenshots/46-wrong-server-address-found.png) · [the fix, tested](evidence/screenshots/47-fix-tested-remotely.png) · [drawings open](evidence/screenshots/48-employee-drawings-open.png)

---

<img src="media/art/07-back-in-production.jpg" alt="Back in Production" width="100%">

## Back in Production

Six tickets came in and six got closed. Both machines were online at the handover check.

![Ticket board with nothing open](evidence/screenshots/58-handover-board-clear.png)

| Ticket | Problem | Result |
|---|---|---|
| 1 | Can't print the job traveler | Resolved |
| 2 | New hire needs access | Resolved, 10 of 10 checks |
| 3 | Temp worker's last day | Resolved, 6 of 6 checks |
| 4 | Server signs in without a password | Resolved |
| 5 | Drawings won't open | Resolved in 15 minutes |
| 6 | Firewall setting off | Resolved |

▶ [Server health check](media/videos/08-health-check.mp4) (0:50) · [Handover](media/videos/09-handover.mp4) (0:20)

### What's still open
A good handover tells the customer what isn't done yet.

- **Windows updates.** Four are waiting on the server. One is critical and was 113 days old. We did **not** press Update All, because that server handles logins, drawings and printing. The plan is in [MAINTENANCE_PLAN.md](docs/MAINTENANCE_PLAN.md). ▶ [Video](media/videos/07-security-debt.mp4) (0:33)
- **Drive encryption.** Neither machine has it yet. The CAD computer has an [open High alert](evidence/screenshots/53-new-alert-drive-not-encrypted.png) for it.

---

## How it's built

Two virtual machines on one 16 GB laptop, on their own plant network.

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#2A1C12','primaryTextColor':'#F2E3C6','primaryBorderColor':'#F4511E','lineColor':'#A6E22E','clusterBkg':'#1A120C','clusterBorder':'#A6E22E','titleColor':'#A6E22E','edgeLabelBackground':'#1A120C'}}}%%
flowchart LR
  subgraph plant["GFF-PLANT-LAN, internal only, 10.77.50.0/24"]
    SRV["GFF-SRV-01<br/>logins, DNS, files, printing"] --- CAD["GFF-CAD-01<br/>CAD workstation"]
  end
  SRV -->|"outbound only"| NET(("Internet"))
  CAD -->|"outbound only"| NET
  NET --> OF["OpenFrame<br/>tickets, remote support, monitoring"]
  OF --> BHC["BlueHippoCyber technician"]
```

| Machine | Role | System | RAM | Plant IP |
|---|---|---|---|---|
| GFF-SRV-01 | Domain controller, DNS, file server | Windows Server 2022 Standard (evaluation) | 2 GB | 10.77.50.10 |
| GFF-CAD-01 | Engineering workstation | Windows 11 Enterprise LTSC (evaluation) | 2 GB, 4 processors | 10.77.50.20 |

**Isolation.** The plant network has no way out. A second network card carries outbound traffic for the management agent, and firewall rules block every other private address, including the laptop itself. Tested 8 of 8 on each machine: [server](evidence/server-isolation-test.txt), [workstation](evidence/workstation-isolation-test.txt).

### Who can open what
| Folder | Can change | Can only read |
|---|---|---|
| 01_Drawings | Engineering | Production, Quality, Management |
| 02_CNC_Programs | Engineering | Production, Management |
| 03_Work_Orders | Production, Management | Engineering, Quality, Maintenance, Shipping, Office |
| 04_Quality | Quality | Engineering, Production, Management |
| 05_Maintenance | Maintenance | Production, Management |
| 06_Safety | Management | Everyone else |
| 07_Shipping | Shipping | Production, Management, Office |
| 08_Office_Private | Office, Management | Nobody |

Tested by signing in with the staff accounts: a machinist can read a drawing but can't change it, and can't open the office folder. [13 of 13 passed](evidence/acceptance-test.txt).

## Problems we hit building it

The full list is in [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md). The best ones:

- **The "isolated" server could still reach the laptop.** The first test failed. VirtualBox has a side door to the host at `10.0.2.2`. We blocked it, tested again, then turned the rule off for a moment to prove the test was real.
- **A restart started installing Windows over a finished computer.** The install disc was still attached. We restored the snapshot, and now the disc comes out first.
- **The laptop ran out of memory.** It dropped to about 250 MB free and the server's clock fell six minutes behind. Smaller machines, built one at a time, fixed it.
- **A restore point froze the CAD computer.** Saving one while it was running locked it up. We don't do live ones on it anymore.

## Rebuild it

<details>
<summary><b>Steps and scripts</b></summary>

1. `python scripts/01-new-lab-credentials.py <private folder>` makes random passwords outside the repo.
2. `scripts/02-build-vm.sh server <private folder>`, then `workstation`. Detach the install disc before the first restart after Setup, or Windows may reinstall itself.
3. Scripts `10` to `14` set up and check the server. `20`, `14` and `21` set up the workstation. Turn off "Localhost Reachable" on each VM's NAT card (`VBoxManage modifyvm <vm> --nat-localhostreachable1=off`).
4. `41-server-isolation-test.ps1` checks the server's isolation. `40-acceptance-test.ps1`, run on the workstation, checks the network, domain, isolation and folder rights.
5. `30-enroll-from-clipboard.ps1` runs a fresh OpenFrame install command inside one VM without printing or saving it.
6. `50-demo-fault.ps1` turns the workstation faults on and off. `51-story-accounts.ps1` runs the new hire and last day chapters. `52-server-health.ps1` is the health check.

</details>

<details>
<summary><b>What's in this repo</b></summary>

| Folder | What's there |
|---|---|
| [`media/`](media/) | Chapter art, previews and full videos |
| [`evidence/`](evidence/) | Test results, and 59 numbered screenshots |
| [`docs/`](docs/) | [Demo runbook](docs/DEMO_RUNBOOK.md), [maintenance plan](docs/MAINTENANCE_PLAN.md), [troubleshooting](docs/TROUBLESHOOTING.md) |
| [`scripts/`](scripts/) | Everything used to build, break, fix and test it |
| [`data/`](data/) | The fictional staff, folders and tickets |

</details>

## What this lab does not show

- **No machine controls.** There's no PLC, HMI or real shop equipment here. This is the IT side that keeps production moving.
- **No updates installed and no drives encrypted.** Both are planned, not done.
- **No printed page.** The lab has no printer.
- **Some videos are replays.** Chapters 1, 3 and 4 were fixed earlier the same day, then broken or reset and filmed again. That's why their tickets already say Resolved. Chapters 2, 5 and 6 were filmed live.
- **The drawings are placeholders.** They're small text files with generic part names, not real CAD files.
- **The art is illustration.** GlitchFlux isn't a real customer.

---

## Is your shop one bad day away from this?

Tell me what's slowing you down. I'll tell you straight whether I can help.

**[Schedule a call](https://calendar.app.google/ikEVkrWRQRKCw77V7)** or text **(863) 440-4145**.

---

<p align="center">
  <b>Built by Keenan McGriff, <a href="https://www.bluehippocyber.com">BlueHippoCyber</a></b><br>
  <sub>Eight years in welding and fabrication. Now I look after the tech behind the shop floor.</sub>
</p>
