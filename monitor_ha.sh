
#!/bin/bash

INTERFACE="ens160"
VIP="192.168.1.100"
STATE_DIR="/var/run"

echo "================================"
echo "       KEEPALIVED HA STATUS"
echo "================================"

# Keepalived service status
if systemctl is-active --quiet keepalived; then
    echo "Keepalived Service : RUNNING"
else
    echo "Keepalived Service : STOPPED"
fi

# Detect current VRRP state from runtime files
STATE="UNKNOWN"

for FILE in "$STATE_DIR"/keepalived*.state \
            "$STATE_DIR"/keepalived/*.state; do

    if [ -f "$FILE" ]; then
        DETECTED=$(cat "$FILE" 2>/dev/null | tr '[:lower:]' '[:upper:]')

        case "$DETECTED" in
            MASTER|BACKUP|FAULT)
                STATE="$DETECTED"
                break
                ;;
        esac
    fi
done

# Fallback: inspect Keepalived logs
if [ "$STATE" = "UNKNOWN" ]; then

    STATE=$(journalctl -u keepalived -n 200 \
        --no-pager -o cat 2>/dev/null |
        grep -Ei "Entering (MASTER|BACKUP|FAULT) STATE" |
        tail -1 |
        sed -E 's/.*Entering (MASTER|BACKUP|FAULT) STATE.*/\1/I' |
        tr '[:lower:]' '[:upper:]')

    [ -z "$STATE" ] && STATE="UNKNOWN"
fi

echo "Keepalived State   : $STATE"

# VIP detection
if ip -4 addr show dev "$INTERFACE" |
    grep -Fq "$VIP"; then
    echo "Virtual IP         : PRESENT ($VIP)"
else
    echo "Virtual IP         : NOT PRESENT"
fi

# NGINX service status
if systemctl is-active --quiet nginx; then
    echo "Nginx Status       : RUNNING"
else
    echo "Nginx Status       : STOPPED"
fi

# VRRP interface
if ip link show "$INTERFACE" >/dev/null 2>&1; then
    echo "Interface Status   : AVAILABLE"
else
    echo "Interface Status   : NOT FOUND"
fi

echo "================================"

