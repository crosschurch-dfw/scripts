#!/bin/bash
# NFW ProPresenter Computer - Scheduled restart with countdown dialog
# Shows a native macOS popup with Delay 10 min / Delay 1 hr / Restart Now.
# After a delay, the dialog re-appears with the same options + a "previously delayed" note.

APP_NAME="ProPresenter"
CAMPUS="North Fort Worth"

# ── Restart action ─────────────────────────────────────────────────────────────
do_restart() {
    osascript -e 'display notification "Restarting now..." with title "Restarting" sound name "Basso"'
    sleep 2
    osascript -e 'tell application "ProPresenter" to quit' 2>/dev/null
    sleep 4
    killall -9 "ProPresenter" 2>/dev/null
    osascript -e 'tell application "System Events" to restart'
}

# ── Countdown notifications (background, killed after dialog responds) ─────────
start_notifications() {
    (
        sleep 60
        osascript -e 'display notification "1 minute until restart — save your ProPresenter show now" with title "Restart Warning" sound name "Basso"'
        sleep 30
        osascript -e 'display notification "30 seconds until restart" with title "Restart Warning" sound name "Basso"'
        sleep 20
        osascript -e 'display notification "10 seconds until restart" with title "Restart Warning" sound name "Basso"'
    ) &
    echo $!
}

# ── Show dialog via osascript ──────────────────────────────────────────────────
# Returns: 1 = Delay 10 min, 2 = Delay 1 hr, 0 = Restart Now / timer expired
show_dialog() {
    local PREV_DELAY="$1"

    local HEADER="CROSS CHURCH — NORTH FORT WORTH"
    local BODY="ProPresenter will be force-quit. Save your show now.

Restarting automatically in 2 minutes if no action is taken."

    if [ -n "$PREV_DELAY" ]; then
        BODY="⚠️  Previously delayed: ${PREV_DELAY}

${BODY}"
    fi

    local RESULT
    RESULT=$(osascript <<ASEOF
set dialogResult to display dialog "${BODY}" with title "${HEADER}" buttons {"Delay 10 min", "Delay 1 hr", "Restart Now"} default button "Restart Now" giving up after 120 with icon caution
if gave up of dialogResult then
    return "0"
end if
set btn to button returned of dialogResult
if btn is "Delay 10 min" then
    return "1"
else if btn is "Delay 1 hr" then
    return "2"
else
    return "0"
end if
ASEOF
)
    echo "$RESULT"
}

# ── Main loop — re-shows dialog after each delay ───────────────────────────────
PREV_DELAY=""

while true; do
    NOTIF_PID=$(start_notifications)

    EXIT_CODE=$(show_dialog "$PREV_DELAY")

    kill "$NOTIF_PID" 2>/dev/null

    case $EXIT_CODE in
        1)
            PREV_DELAY="10 min"
            osascript -e 'display notification "Restart delayed 10 minutes. Dialog will return automatically." with title "Restart Delayed"'
            sleep 600
            ;;
        2)
            PREV_DELAY="1 hr"
            osascript -e 'display notification "Restart delayed 1 hour. Dialog will return automatically." with title "Restart Delayed"'
            sleep 3600
            ;;
        *)
            do_restart
            break
            ;;
    esac
done
