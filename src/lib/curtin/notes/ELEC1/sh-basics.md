[!] **Your elective isn't chosen yet.** The 2026 factsheet lists ISEC2002 Server Hardening as an option, and it fits your home server plans, so these notes give a head start on it. If you pick something else, rename the slot in the course map and these notes can be replaced.

**Hardening** means reducing a server's **attack surface**: fewer ways in, fewer privileges, and knowing when something goes wrong.

## The principles

- **Least privilege**: every user and service gets only what it needs.
- **Minimise**: remove or disable services and packages you don't use.
- **Defence in depth**: several layers, so one mistake isn't fatal (your Bloxy site's three-layer security is the same idea).
- **Patch**: most break-ins use old, already-fixed bugs.
- **Log and monitor**: you can't respond to what you can't see.

## Users and permissions

- Don't log in as root; use a normal user and `sudo` for admin tasks.
- Check who can sudo, and remove old accounts.
- File permissions: `chmod 600` for private keys; nothing world-writable that shouldn't be (`find / -perm -0002 -type f 2>/dev/null`).

## What's listening?

`ss -tulpn` lists every listening port and the program behind it. Each one is a door: if you don't know why it's open, find out or close it.

## Updates

On a normal distro: `sudo apt update && sudo apt upgrade` (Debian/Ubuntu) or `sudo dnf upgrade` (Fedora). Bazzite is **image-based** (it updates the whole system image with `rpm-ostree`), which already makes it harder to tamper with, and lets you roll back a bad update.

## Check yourself

1. What does least privilege mean for a web server process?
2. Which command shows listening ports?
3. Why are unpatched systems the most common way in?
