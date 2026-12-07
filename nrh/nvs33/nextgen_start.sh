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

# Set RTMP destination
curl -s -u "admin:000000" -X POST "$NVS" \
  -H "Content-Type: application/json" \
  -d "{\"sessid\":\"$SESSID\",\"Function\":\"APPS_SET_RTMP_PROPERTY\",\"RtmpUrl0\":\"rtmps://rtmp-global.cloud.vimeo.com:443/live\",\"RtmpStreamName0\":\"00ea428d-6dc2-4a13-92b7-30b173b00b0b\",\"RtmpAccount0\":\"info@nrhbc.org\",\"RtmpPassword0\":\"nrhW0rsh1p1\",\"RtmpUrl1\":\"\",\"RtmpStreamName1\":\"\",\"RtmpAccount1\":\"\",\"RtmpPassword1\":\"\",\"RtmpUrl2\":\"\",\"RtmpStreamName2\":\"\",\"RtmpAccount2\":\"\",\"RtmpPassword2\":\"\",\"RtmpUrl3\":\"\",\"RtmpStreamName3\":\"\",\"RtmpAccount3\":\"\",\"RtmpPassword3\":\"\",\"RtmpRepublish\":0,\"EngineNum\":0,\"Audio_only0\":\"0\"}" > /dev/null 2>&1

sleep 1

# Configure recording to USB
FNAME="SS-$(date +%Y%m%d_%H%M)"
curl -s -u "admin:000000" -X POST "$NVS" \
  -H "Content-Type: application/json" \
  -d "{\"sessid\":\"$SESSID\",\"Function\":\"APPS_SET_RECORD_PROPERTY\",\"FileName\":\"$FNAME\",\"FileSize\":\"4096\",\"LoopRecord\":0}" > /dev/null 2>&1

sleep 1

# Start recording
curl -s -u "admin:000000" -X POST "$NVS" \
  -H "Content-Type: application/json" \
  -d "{\"sessid\":\"$SESSID\",\"Function\":\"APPS_SET_RECORD_STATUS\",\"Status\":1,\"EncoderNum\":1,\"OperationMode\":0}" > /dev/null 2>&1

sleep 1

# Start streaming
curl -s -u "admin:000000" -X POST "$NVS" \
  -H "Content-Type: application/json" \
  -d "{\"sessid\":\"$SESSID\",\"Function\":\"APPS_SET_STREAMING_STATUS\",\"StreamType\":\"1\",\"EncoderNum\":2,\"OperationMode\":0,\"AutoSTREAM\":\"0\",\"Status\":1}" > /dev/null 2>&1

echo "NextGen stream started"
