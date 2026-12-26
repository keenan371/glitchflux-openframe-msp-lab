"""Generate random lab-only passwords into a private folder. Prints names only, never values.
Usage: python 01-new-lab-credentials.py <private_vault_dir>"""
import pathlib, secrets, string, sys
vault = pathlib.Path(sys.argv[1]); d = vault / "GLITCHFLUX_LAB"
if d.exists(): sys.exit("credentials already exist, not overwriting")
def pw(n=20):
    a = string.ascii_letters + string.digits + "-_=+."
    while True:
        p = "".join(secrets.choice(a) for _ in range(n))
        if any(c.islower() for c in p) and any(c.isupper() for c in p) and any(c.isdigit() for c in p) and p[0].isalpha(): return p
d.mkdir()
for name in ("labadmin", "administrator", "dsrm", "staff-users"):
    (d / f"{name}.txt").write_text(pw(), encoding="ascii", newline="")
    print("created", name)
(d / "README.md").write_text(
 "# GlitchFlux lab logins (fictional company, lab VMs only)\n"
 "Random passwords made by 01-new-lab-credentials.py. One password per file.\n"
 "- `labadmin.txt`: local admin on both VMs\n- `administrator.txt`: built-in Administrator (domain admin on GFF-SRV-01)\n"
 "- `dsrm.txt`: directory restore mode\n- `staff-users.txt`: shared by all 14 fictional staff logins\n"
 "Never copy these into Notion, GitHub or a recording.\n", encoding="utf-8")
