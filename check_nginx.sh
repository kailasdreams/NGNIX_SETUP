#!/bin/bash
# /usr/local/bin/check_nginx.sh

# Check if Nginx process is running
if ! pgrep -x "nginx" > /dev/null; then
    exit 1
fi

# Check if Nginx responds to requests
if ! curl -sf http://127.0.0.1/health > /dev/null 2>&1; then
    exit 1
fi

# All checks passed
exit 0
