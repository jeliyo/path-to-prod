#!/usr/bin/env bash
# Usage: demo/watch.sh https://invoices-web.onrender.com
URL="${1:?usage: demo/watch.sh <prod-url>}"; while true; do echo "$(date +%T) $(curl -s -o /dev/null -w '%{http_code}' --max-time 3 "$URL/")"; sleep 0.5; done
