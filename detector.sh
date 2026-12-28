#!/bin/bash
LIMIT=${1:-3}
LOGS=$(journalctl -u ssh --no-pager)
FAILED=$(echo "$LOGS" | grep "Failed password")

if [ -z "$FAILED" ]; then
    echo "No failed logins found."
    exit 0
fi

IPS=$(echo "$FAILED" | grep -oE 'from [0-9a-f.:]+ port' | awk '{print $2}' | sort | uniq -c | sort -nr)
echo "== Failed attempts per IP =="
echo "$IPS"

echo "== Usernames tried =="
echo "$FAILED" | sed -E 's/.*Failed password for (invalid user )?([^ ]+) from.*/\2/' | sort | uniq -c | sort -nr

echo "== Suspicious IPs ($LIMIT or more failures) =="
echo "$IPS" | while read -r count ip; do
    if [ "$count" -ge "$LIMIT" ]; then
        echo "ALERT: $ip failed $count times"
        if echo "$LOGS" | grep "Accepted" | grep -qF "from $ip port"; then
            echo "  WARNING: $ip also had a successful login"
        fi
    fi
done
