# Weekly Hostname Rotator (Arch Linux)

A small and safe Bash script for Arch Linux that automatically changes the system
hostname once per week. The hostname is randomly selected from a predefined list.

The script also keeps `/etc/hosts` in sync to prevent common issues such as:

- `sudo: unable to resolve host`
- broken local hostname resolution
- misconfigured loopback entries

This project is intended for **personal laptops, desktops, and non-critical systems**.

---

## ✨ Features

- Random hostname selection from a user-defined list
- Never reuses the current hostname
- Updates `/etc/hosts` safely (keeps `localhost` intact)
- Uses `hostnamectl` (systemd-native)
- Logs all hostname changes
- Works with `systemd` timers
- Fully compatible with Arch Linux

---

## ⚠️ Intended Use

✅ Personal laptops  
✅ Workstations  
✅ Demo / hacker-style systems  

❌ Servers with fixed DNS names  
❌ Clusters (Kubernetes, Ceph, Proxmox, etc.)  
❌ Mail servers or certificate-bound FQDN systems  

---

## 📁 Files & Paths

| Path | Description |
|-----|------------|
| `/etc/rotating_hostnames.txt` | List of allowed hostnames (one per line) |
| `/usr/local/bin/rotate_hostname.sh` | Main hostname rotation script |
| `/var/log/hostname-rotate.log` | Log file |

---

## 🧩 Hostname List

Create the hostname list file:

```bash
sudo nano /etc/rotating_hostnames.txt
```

## Example content:

ph0enix
packetghost
wirewyrm
bitninja
voidwalker

## Rules:

- One hostname per line
- No spaces
- Lowercase recommended
- Must be valid Linux hostnames

# 🚀 Installation
## 1. Install the script

Copy the script to:
```bash
sudo nano /usr/local/bin/rotate_hostname.sh
```

Paste the script contents (see below).

Make it executable:

```bash
sudo chmod +x /usr/local/bin/rotate_hostname.sh
```

## 2. Manual test

Run once to verify everything works:

```bash
sudo /usr/local/bin/rotate_hostname.sh
```

Check:
```bash
hostname
cat /etc/hosts
```

# ⏰ Automatic Weekly Execution (systemd)
##Service file

Create the service:

```bash
sudo nano /etc/systemd/system/rotate-hostname.service
```

```ini
[Unit]
Description=Rotate system hostname

[Service]
Type=oneshot
ExecStart=/usr/local/bin/rotate_hostname.sh
```

## Timer file

Create the timer:

```bash
sudo nano /etc/systemd/system/rotate-hostname.timer
```

```ini
[Unit]
Description=Weekly hostname rotation

[Timer]
OnCalendar=weekly
Persistent=true

[Install]
WantedBy=timers.target
```

## Enable the timer
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now rotate-hostname.timer
```

Verify:

```bash
systemctl list-timers | grep rotate-hostname
```

# 🔐 SSH & Security Notes

Changing the hostname does NOT regenerate SSH host keys

- SSH clients connecting via hostname may show a warning
- Connecting via IP address avoids this
- /etc/hosts modification only affects 127.0.1.1
- 127.0.0.1 localhost is never modified

# 📝 Logging

All changes are logged to:

```text
/var/log/hostname-rotate.log
```

Example log entry:

```pgsql
Mon Dec 16 12:00:01 CET 2025: Hostname changed from 'ph0enix' to 'packetghost' and /etc/hosts updated
```

# 🧠 How It Works (Short)

1. Reads available hostnames from /etc/rotating_hostnames.txt
2. Picks a random hostname different from the current one
3. Applies it using hostnamectl
4. Updates /etc/hosts (127.0.1.1 only)
5. Writes a log entry

# 📜 License

MIT License
Use freely. No warranty. Hacker responsibly ☠️
