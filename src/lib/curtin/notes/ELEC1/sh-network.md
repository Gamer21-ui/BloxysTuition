## SSH done safely

- Use **keys**, not passwords: `ssh-keygen -t ed25519`, then `ssh-copy-id user@server`.
- In `/etc/ssh/sshd_config`: `PasswordAuthentication no` and `PermitRootLogin no`, then restart sshd. (Test a second session before closing the first, so you can't lock yourself out.)
- Optionally limit who may log in (`AllowUsers fun`).
- **fail2ban** blocks addresses after repeated failed logins.

## Firewalls

Default **deny incoming**, then allow only what's needed.

- Ubuntu: `ufw default deny incoming`, `ufw allow 22/tcp`, `ufw enable`.
- Fedora and Bazzite: `firewalld` with zones: `firewall-cmd --list-all`.

## Remote access without opening ports

Instead of forwarding ports on your home router (which exposes the server to the whole internet), use a VPN like **Tailscale** (on your to-do list for the Bazzite PC) or WireGuard: only your devices can reach the server, and nothing is open to the internet.

## Services

- Run services as their own unprivileged user.
- Containers (Podman) add isolation; run them rootless where you can.
- Only bind a service to `127.0.0.1` if nothing else needs to reach it.

## Logs and auditing

- `journalctl -u sshd` shows SSH logins and failures.
- `last` shows recent logins.
- Check logs regularly or send them somewhere you'll see alerts.

## Check yourself

1. Which two sshd settings stop password guessing and direct root logins?
2. Why is a VPN safer than port forwarding for reaching a home server?
3. What does a default deny incoming firewall policy mean?
