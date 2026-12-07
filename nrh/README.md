# NRH — North Richland Hills

Scripts for the NRH FOH iMac at `172.16.0.X` (see `config.sh` for exact IPs).

## Systems

| Folder | What it controls |
|--------|-----------------|
| `nvs33/` | NVS-33 encoder — start/stop livestreams and recordings |
| `kaleo/` | Kaleo translation — start/stop live translation stream |
| `projectors/` | Projector power on/off and status poll |

## FOH iMac Details

- **User:** `ccdfwnrhfoh`
- **Scripts location on iMac:** `/Users/ccdfwnrhfoh/Documents/Scripts/`
- **Launcher:** Script Launcher app (buttons on the FOH desktop)

## Deploying Updated Scripts

From your Mac, run:

```bash
IMAC="ccdfwnrhfoh@<NRH_IMAC_IP>"

# NVS-33
scp nrh/nvs33/*.sh "$IMAC:/Users/ccdfwnrhfoh/Documents/Scripts/"

# Kaleo
scp nrh/kaleo/*.sh "$IMAC:/Users/ccdfwnrhfoh/Documents/Scripts/"

# Fix permissions after copy
ssh "$IMAC" "chmod +x /Users/ccdfwnrhfoh/Documents/Scripts/*.sh"
```

## NVS-33 Encoder (`nvs33/`)

Controls the NVS-33 video encoder at `172.16.0.5` via its JSON-RPC API (`/_dev0`).

| Script | What it does |
|--------|-------------|
| `worship_start.sh` | Starts Worship stream + recording (Record+Stream mode) |
| `nextgen_start.sh` | Starts NextGen stream + recording (Record+Stream mode) |
| `stop.sh` | Stops both stream and recording |
| `worship_start_streamonly.sh` | Stream only — no recording (backup) |
| `nextgen_start_streamonly.sh` | Stream only — no recording (backup) |
| `stop_streamonly.sh` | Stops stream-only mode |

**Mode note:** The encoder is set to "Record and Stream" mode. The `_streamonly` scripts are kept as backups in case that mode changes back.

**Recording filenames:** Auto-named `SS-YYYYMMDD_HHMM` on the USB drive.

**If a stream fails to start:** Check that the encoder is reachable at `172.16.0.5` and that the mode in the encoder web UI matches the script being used.

## Kaleo Translation (`kaleo/`)

Controls the Kaleo live translation service at `app.withkaleo.com`.

| Script | What it does |
|--------|-------------|
| `kaleo_start.sh` | Opens Chrome to Kaleo and clicks Start Streaming |
| `kaleo_stop.sh` | Finds the existing Kaleo Chrome tab and clicks Stop Streaming |

**Important:** Both scripts use AppleScript to control Google Chrome directly. This is intentional — Kaleo ties translation sessions to the authenticated browser session that started them. Using the API separately causes `STALE_SESSION` errors.

**If stop fails:** Make sure the Kaleo tab is still open in Chrome (don't close it after starting). The stop script searches all Chrome windows for a `withkaleo.com` tab.

## Projectors (`projectors/`)

Controls the three NRH projectors (center, left, right) via PJ Link or similar protocol.

| Script | What it does |
|--------|-------------|
| `center_on/off.sh` | Center projector power |
| `left_on/off.sh` | Left projector power |
| `right_on/off.sh` | Right projector power |
| `poll.sh` | Check all projector statuses |
