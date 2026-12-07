#!/bin/bash
# Polls all 3 projectors every 5 seconds and updates Companion custom variables.
# Start this via a Companion trigger on startup (Script Launcher, run in background).
# Custom variables required in Companion: projector_left_on, projector_center_on, projector_right_on

COMPANION="http://127.0.0.1:8000"

check_projector() {
  local IP=$1
  local VAR=$2
  STATUS=$(curl -s --connect-timeout 2 -X POST "http://$IP/cgi-bin/web.cgi" \
    -H "Content-Type: application/json" \
    -H "X-Requested-With: XMLHttpRequest" \
    -d '{"req":{"type":"get","category":"control","lang":"en"}}')
  IS_ON=$(echo "$STATUS" | python3 -c "import sys,json; d=json.load(sys.stdin); print('true' if d['current_power_is_on'] else 'false')" 2>/dev/null)
  if [ -n "$IS_ON" ]; then
    curl -s -X POST "$COMPANION/api/custom-variable/$VAR/value" \
      -H "Content-Type: text/plain" \
      -d "$IS_ON"
  fi
}

while true; do
  check_projector "192.168.0.101" "projector_left_on"
  check_projector "192.168.0.102" "projector_center_on"
  check_projector "192.168.0.103" "projector_right_on"
  sleep 5
done
