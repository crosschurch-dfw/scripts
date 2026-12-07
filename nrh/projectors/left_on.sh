#!/bin/bash
STATUS=$(curl -s -X POST "http://192.168.0.101/cgi-bin/web.cgi" \
  -H "Content-Type: application/json" \
  -H "X-Requested-With: XMLHttpRequest" \
  -d '{"req":{"type":"get","category":"control","lang":"en"}}')

IS_ON=$(echo "$STATUS" | python3 -c "import sys,json; print(json.load(sys.stdin)['current_power_is_on'])" 2>/dev/null)

if [ "$IS_ON" = "False" ]; then
  curl -s -X POST "http://192.168.0.101/cgi-bin/web.cgi" \
    -H "Content-Type: application/json" \
    -H "X-Requested-With: XMLHttpRequest" \
    -d '{"req":{"type":"send","category":"control"},"param":{"command":{"category":"4054","code":"15"}}}'
fi
