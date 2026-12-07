# NFW — North Fort Worth

Scripts for the NFW FOH computers.

## Systems

| Folder | What it controls |
|--------|-----------------|
| `kaleo/` | Kaleo translation — start/stop live translation stream |
| `restart/` | Countdown restart dialogs for ProPresenter Mac and Audio Mac |

## Deploying Scripts

```bash
# ProPresenter Mac
PP_MAC="<username>@<NFW_PP_MAC_IP>"
scp nfw/restart/propresenter_restart.sh "$PP_MAC:/path/to/Scripts/"
ssh "$PP_MAC" "chmod +x /path/to/Scripts/propresenter_restart.sh"

# Audio Mac
AUDIO_MAC="<username>@<NFW_AUDIO_MAC_IP>"
scp nfw/restart/audio_restart.sh "$AUDIO_MAC:/path/to/Scripts/"
ssh "$AUDIO_MAC" "chmod +x /path/to/Scripts/audio_restart.sh"
```

## Kaleo Translation (`kaleo/`)

Same AppleScript-based approach as NRH. See [nrh/README.md](../nrh/README.md#kaleo-translation) for the full explanation of why AppleScript is used instead of the API.

| Script | What it does |
|--------|-------------|
| `kaleo_start.sh` | Opens Chrome to Kaleo and clicks Start Streaming |
| `kaleo_stop.sh` | Finds the existing Kaleo Chrome tab and clicks Stop Streaming |

## Computer Restart Scripts (`restart/`)

Branded countdown popup (Cross Church cream/teal colors) with a live 2-minute timer.

| Script | Computer | App force-quit |
|--------|----------|---------------|
| `propresenter_restart.sh` | ProPresenter Mac | ProPresenter |
| `audio_restart.sh` | Audio Mac | Smaart |

**Buttons:**
- **Delay 10 min** — dialog closes, reappears after 10 minutes with a "Previously delayed" banner
- **Delay 1 hr** — same, but waits 1 hour
- **Restart Now** — quits the app and restarts immediately
- *(No action for 2 min)* — auto-restarts

**Requirements:** `python3` with `tkinter`. Verify on the target Mac:
```bash
python3 -c "import tkinter; print('OK')"
```
If this fails, the script automatically falls back to a standard macOS system dialog with the same buttons.
