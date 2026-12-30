#!/bin/bash

URL="${1:-https://wisecow.test:9443}"
LOG_FILE="$HOME/application_health.log"

STATUS=$(curl --noproxy '*' \
    --cacert "$HOME/wisecow-tls/tls.crt" \
    --resolve wisecow.test:9443:192.168.0.39 \
    -s -o /dev/null -w "%{http_code}" \
    --max-time 10 "$URL")

RESULT=$?

if [ "$RESULT" -eq 0 ] && [[ "$STATUS" =~ ^2[0-9][0-9]$ ]]; then
    MESSAGE="Application is UP"
    EXIT_CODE=0
else
    MESSAGE="ALERT: Application is DOWN or unhealthy"
    EXIT_CODE=1
fi

{
    echo "Date: $(date)"
    echo "Application: $URL"
    echo "HTTP Status: $STATUS"
    echo "$MESSAGE"
    echo "------------------------------"
} | tee -a "$LOG_FILE"

exit "$EXIT_CODE"
