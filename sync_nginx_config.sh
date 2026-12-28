#!/bin/bash
# /usr/local/bin/sync_nginx_config.sh

# Run on master to sync to backup
rsync -avz --delete \
    /etc/nginx/ \
    nginx-backup:/etc/nginx/

# Test and reload on backup
ssh nginx-backup 'nginx -t && systemctl reload nginx'
