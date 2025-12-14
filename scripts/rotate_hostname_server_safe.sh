#!/bin/bash
# rotate_hostname_server_safe.sh
# Safer hostname rotator with extra checks for server-like environments.

set -euo pipefail

HOSTLIST="/etc/rotating_hostnames.txt"
LOGFILE="/var/log/hostname-rotate.log"
HOSTS_FILE="/etc/hosts"

CURRENT_HOST="$(hostname)"
NEW_HOST=""

log() {
  echo "$(date): $*" >> "$LOGFILE"
}

die() {
  log "ABORT: $*"
  exit 1
}

# --- Basic requirements ---
[[ -f "$HOSTLIST" ]] || die "Hostname list not found: $HOSTLIST"
command -v hostnamectl >/dev/null 2>&1 || die "hostnamectl not found"
[[ -w "$HOSTS_FILE" ]] || die "/etc/hosts not writable (run as root?)"

# --- Server-safety checks (conservative) ---

# 1) If SSH daemon is running, treat as server-like and abort by default
if systemctl is-active --quiet sshd; then
  die "sshd is active; refusing to rotate hostname on a likely server."
fi

# 2) If system has a non-empty /etc/machine-info with PRETTY_HOSTNAME or a fixed deployment hint
if [[ -f /etc/machine-info ]] && grep -qE '^(PRETTY_HOSTNAME|CHASSIS|DEPLOYMENT)=' /etc/machine-info; then
  die "machine-info suggests a managed system; refusing to rotate hostname."
fi

# 3) If hostname looks like an FQDN (contains a dot), abort
if [[ "$CURRENT_HOST" == *.* ]]; then
  die "Current hostname looks like an FQDN ($CURRENT_HOST); refusing to rotate."
fi

# 4) If NetworkManager has a configured hostname (possible policy), abort
if [[ -f /etc/NetworkManager/NetworkManager.conf ]] && grep -qE '^\s*hostname\s*=' /etc/NetworkManager/NetworkManager.conf; then
  die "NetworkManager.conf sets hostname; refusing to rotate."
fi

# --- Pick a random hostname that is not the current one ---
NEW_HOST="$(shuf -n1 "$HOSTLIST")"
if [[ "$NEW_HOST" == "$CURRENT_HOST" ]]; then
  NEW_HOST="$(grep -v "^$CURRENT_HOST$" "$HOSTLIST" | shuf -n1 || true)"
fi
[[ -n "$NEW_HOST" ]] || die "Could not pick a new hostname (list too small?)"

# Validate hostname characters (simple, safe subset)
if ! [[ "$NEW_HOST" =~ ^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$ ]]; then
  die "Invalid hostname format: $NEW_HOST"
fi

# --- Apply hostname ---
hostnamectl set-hostname "$NEW_HOST"

# --- Update /etc/hosts (only 127.0.1.1 line) ---
if grep -q "^127\.0\.1\.1" "$HOSTS_FILE"; then
  sed -i "s/^127\.0\.1\.1.*/127.0.1.1   $NEW_HOST/" "$HOSTS_FILE"
else
  echo "127.0.1.1   $NEW_HOST" >> "$HOSTS_FILE"
fi

log "Hostname changed from '$CURRENT_HOST' to '$NEW_HOST' and /etc/hosts updated (server-safe mode)."
