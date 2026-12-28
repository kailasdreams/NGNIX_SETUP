
#!/bin/bash

STATE="$1"
STATE_FILE="/run/keepalived_VI_1.state"

case "$STATE" in
    MASTER|BACKUP|FAULT)
        ;;
    *)
        echo "Invalid Keepalived state: $STATE"
        exit 1
        ;;
esac

# Write state atomically
echo "$STATE" > "${STATE_FILE}.tmp"
mv "${STATE_FILE}.tmp" "$STATE_FILE"

# Record state transition in system journal
logger -t keepalived-ha "VI_1 state changed to $STATE"

exit 0

