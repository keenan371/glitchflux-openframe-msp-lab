# Maintenance plan: GlitchFlux Fabrication

**A plan only. Nothing on this page has been installed or turned on.** Findings are from OpenFrame on December 30, 2026.

## What needs work
| Item | Machine | Rating in OpenFrame | Plan |
|---|---|---|---|
| KB5122882, September 2026 cumulative update, 113 days old | GFF-SRV-01 | Critical | First |
| KB5139776, December 2026 .NET update, 22 days old | GFF-SRV-01 | Important | Same window |
| KB890830, Malicious Software Removal Tool | GFF-SRV-01 | Not rated | Same window |
| A February 2022 preview update, 1,779 days old | GFF-SRV-01 | Not rated | Check if a newer update replaces it. Skip it if so |
| Drive not encrypted | GFF-SRV-01 | Shown in security status | Decide after the updates |
| Drive C not encrypted | GFF-CAD-01 | High | Decide after the updates |

## Why not press Update All
The server handles logins, drawings and printing. If it restarts in the middle of a shift, the floor stops.

## The window
1. Operations picks a time when nobody is running jobs.
2. Shut the server down and save a restore point. Not a live one, because a live one froze GFF-CAD-01.
3. Install the critical update. Restart.
4. Run `scripts/52-server-health.ps1`. Test one login, one drawing and the print service.
5. Install the rest, restart and test again.
6. If a check fails, stop and go back to the restore point.
7. Write the result in a ticket.

A lab with one domain controller can go back to a restore point. A real shop needs a tested backup, not just a snapshot.

## Drive encryption
Save the recovery keys somewhere safe and test one before turning it on. Losing the key means losing the drive.
