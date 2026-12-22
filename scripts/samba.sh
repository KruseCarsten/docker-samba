#!/bin/sh
set -eu

SAMBA_USER="${SAMBA_USER:-smbuser}"
SAMBA_PASS="${SAMBA_PASS:-}"
SAMBA_SHARE="${SAMBA_SHARE:-share}"
SAMBA_WORKGROUP="${SAMBA_WORKGROUP:-WORKGROUP}"
SAMBA_UID="${SAMBA_UID:-1000}"
SAMBA_GID="${SAMBA_GID:-1000}"
CONFIG_FILE="/etc/samba/smb.conf"

# Adjust UID/GID if requested
if [ "$(id -g smb)" != "$SAMBA_GID" ]; then
    groupmod -o -g "$SAMBA_GID" smb
fi
if [ "$(id -u smbuser)" != "$SAMBA_UID" ]; then
    usermod -o -u "$SAMBA_UID" smbuser
fi

# Create custom user if SAMBA_USER differs from default smbuser
if [ "$SAMBA_USER" != "smbuser" ] && ! id "$SAMBA_USER" >/dev/null 2>&1; then
    adduser -S -D -H -h /tmp -s /sbin/nologin -G smb -u "$SAMBA_UID" -o "$SAMBA_USER"
fi

# Generate default smb.conf if none is mounted/present
if [ ! -f "$CONFIG_FILE" ]; then
    cat <<EOF > "$CONFIG_FILE"
[global]
   workgroup = ${SAMBA_WORKGROUP}
   server string = Samba Docker Server
   security = user
   map to guest = Bad User
   server min protocol = SMB2
   load printers = no
   printing = bsd
   printcap name = /dev/null
   disable spoolss = yes
   log file = /var/log/samba/log.%m
   max log size = 50

[${SAMBA_SHARE}]
   path = /mnt
   browseable = yes
   read only = no
   guest ok = no
   valid users = ${SAMBA_USER}
   force user = ${SAMBA_USER}
   force group = smb
EOF
fi

# Set Samba password if provided
if [ -n "$SAMBA_PASS" ]; then
    printf "%s\n%s\n" "$SAMBA_PASS" "$SAMBA_PASS" | smbpasswd -a -s "$SAMBA_USER" >/dev/null
    smbpasswd -e "$SAMBA_USER" >/dev/null
fi

# Ensure directories and permissions exist
mkdir -p /var/log/samba /var/cache/samba /var/lib/samba /run/samba /mnt
chown -R "${SAMBA_USER}:smb" /mnt

# Verify smb.conf before starting
if ! testparm -s "$CONFIG_FILE" >/dev/null 2>/var/log/samba/testparm.log; then
    echo "ERROR: Invalid smb.conf! Details:" >&2
    cat /var/log/samba/testparm.log >&2
    exit 1
fi

# Run optional NetBIOS daemon in background if needed
nmbd -D

# Start smbd in foreground so tini can manage signals properly
exec smbd --foreground --no-process-group
