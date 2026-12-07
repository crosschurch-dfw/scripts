#!/bin/bash
NVS="http://172.16.0.5/_dev0"

LOGIN=$(curl -s -u "admin:000000" -X POST "$NVS" \
  -H "Content-Type: application/json" \
  -d '{"login":"admin:000000"}')

SESSID=$(echo "$LOGIN" | grep -o '"sessid":"[^"]*"' | cut -d'"' -f4)

if [ -z "$SESSID" ]; then
  echo "Login failed"
  exit 1
fi

curl -s -u "admin:000000" -X POST "$NVS" \
  -H "Content-Type: application/json" \
  -d "{\"sessid\":\"$SESSID\",\"Function\":\"APPS_SET_STREAMING_STATUS\",\"StreamType\":\"1\",\"EncoderNum\":1,\"OperationMode\":1,\"AutoSTREAM\":\"0\",\"Status\":0}" > /dev/null 2>&1

echo "Stream stopped"
