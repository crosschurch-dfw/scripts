# NVS-33 Encoder Scripts

Controls the NVS-33 at `172.16.0.5` via its JSON-RPC API.

## Quick Reference

| Want to... | Run |
|-----------|-----|
| Start Worship stream | `worship_start.sh` |
| Start NextGen stream | `nextgen_start.sh` |
| Stop everything | `stop.sh` |

## How It Works

1. Script logs into the encoder with `admin:000000`
2. Gets a session token (`sessid`)
3. Sets RTMP destination (stream key)
4. Configures recording to USB (`SS-YYYYMMDD_HHMM`)
5. Starts recording, then streaming

## Troubleshooting

**"Login failed"** — Encoder may be off or unreachable. Check `172.16.0.5` in a browser.

**Stream starts but no video on YouTube/Vimeo** — RTMP stream key may have changed. Update it in the script under `RtmpStreamName0`.

**Recording doesn't appear on USB** — Check USB drive is inserted. Recording filename is `SS-YYYYMMDD_HHMM`.

**Stream fails after encoder settings change** — If someone changes the encoder from "Record and Stream" to "Stream only" mode, use the `_streamonly` scripts instead.

## Stream Keys

| Service | Script | Key location |
|---------|--------|-------------|
| Worship | `worship_start.sh` | `RtmpStreamName0` variable |
| NextGen | `nextgen_start.sh` | `RtmpStreamName0` variable |
