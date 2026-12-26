# Problems hit during the build

**Windows Setup: "cannot find the Microsoft Software License Terms."**
VirtualBox writes an empty product key into its answer file. Evaluation media has no key to match, so Setup stops. Fix: use a copy of the template with the `ProductKey` block removed.

**VirtualBox could not run commands in the finished VM.**
The guest tools were installed but had never been restarted, so the command service never came up. Fix: end the post-install step with a reboot.

**The host ran out of memory.**
With 3 GB given to the server, the 16 GB laptop dropped to about 250 MB free and started swapping heavily (about 16,000 pages per second). The VM clock fell six minutes behind and it stopped responding. Fix: power off the VM, reduce the server to 2 GB, and build one VM at a time. Free host memory, not the VM settings, was the real limit.

**Git Bash changed a VirtualBox group name into a Windows path.**
`/GlitchFlux` became `C:/Program Files/Git/GlitchFlux`. Fix: `MSYS_NO_PATHCONV=1`.

**The "isolated" server could still reach the laptop.**
The first isolation test failed twice: file sharing (445) and the local AI service (11434) on the laptop both answered at 10.0.2.2. VirtualBox NAT maps that address to the host's own loopback, so blocking the usual private ranges was not enough. Fix: a firewall rule for 10.0.2.2 and VirtualBox's "Localhost Reachable" setting turned off. The retest passed 8 of 8, and turning the rule off for a moment made the laptop reachable again, which proved the test was real.

**No one could sign in right after the server became a domain controller.**
The promotion pauses the logon service until a restart. Fix: the promotion script now ends with a restart.

**The workstation could reach the internet but not OpenFrame.**
VirtualBox handed it the home router as its name server, and the isolation rule blocks that address. Fix: use VirtualBox's own resolver, 10.0.2.3.

**A restart began installing Windows over the finished workstation.**
The unattended install disc was still attached, and a cold start booted from it. Recovery: power off and restore the snapshot. The drive check found no errors. Fix: detach the disc as soon as Setup finishes, before the first snapshot.
