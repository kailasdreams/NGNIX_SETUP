#!/bin/bash
# /usr/local/bin/notify_master.sh

echo "$(date): Becoming MASTER" >> /var/log/keepalived_state.log
echo "MASTER" > /run/keepalived.state

# Optional: Send alert
curl -X POST https://alerts.example.com/webhook \
    -d '{"message": "Nginx failover: server became MASTER"}'
