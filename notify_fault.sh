#!/bin/bash
# /usr/local/bin/notify_fault.sh

echo "$(date): Entering FAULT state" >> /var/log/keepalived_state.log
echo "FAULT" > /run/keepalived.state

# Send critical alert
curl -X POST https://alerts.example.com/webhook \
    -d '{"message": "CRITICAL: Nginx entered FAULT state"}'
