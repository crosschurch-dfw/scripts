#!/bin/bash
# NFW ProPresenter Computer - Scheduled restart with countdown window
# Shows a branded popup with Delay 10 min / Delay 1 hr / Restart Now.
# After a delay, the dialog re-appears with the same options + a "previously delayed" note.

APP_NAME="ProPresenter"
CAMPUS="North Fort Worth"

# ── Restart action ────────────────────────────────────────────────────────────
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
        osascript -e 'display notification "1 minute until restart — save your work now" with title "Restart Warning" sound name "Basso"'
        sleep 30
        osascript -e 'display notification "30 seconds until restart" with title "Restart Warning" sound name "Basso"'
        sleep 20
        osascript -e 'display notification "10 seconds until restart" with title "Restart Warning" sound name "Basso"'
    ) &
    echo $!
}

# ── Show countdown dialog (Python preferred, AppleScript fallback) ─────────────
# Args: $1 = previous delay label (empty string on first run)
show_dialog() {
    local PREV_DELAY="$1"

    TMPPY=$(mktemp /private/tmp/restart_dialog_XXXXXX.py)
    cat > "$TMPPY" << 'PYEOF'
import sys, tkinter as tk

APP        = sys.argv[1] if len(sys.argv) > 1 else "the app"
CAMPUS     = sys.argv[2] if len(sys.argv) > 2 else ""
PREV_DELAY = sys.argv[3] if len(sys.argv) > 3 else ""
SECS       = 120
left       = [SECS]
pick       = [None]

def choose(v):
    pick[0] = v
    root.quit()

def tick():
    if pick[0] is None and left[0] > 0:
        left[0] -= 1
        m, s = divmod(left[0], 60)
        clbl.config(text=f"{m}:{s:02d}")
        if left[0] <= 10:
            clbl.config(fg="#c0392b")
        elif left[0] <= 30:
            clbl.config(fg="#c47c00")
        root.after(1000, tick)
    elif pick[0] is None:
        choose(0)

BG   = "#f2f1e8"
FG   = "#1c1c1c"
TEAL = "#488093"
MUTE = "#7a7a72"
BTN  = "#dedad0"
BORD = "#dedad0"

root = tk.Tk()
root.title("Scheduled Restart")
root.resizable(False, False)
root.attributes("-topmost", True)
root.configure(bg=BG)

W, H = 460, 310 if PREV_DELAY else 290
root.geometry(f"{W}x{H}+{(root.winfo_screenwidth()-W)//2}+{(root.winfo_screenheight()-H)//3}")

# Teal accent bar
tk.Frame(root, bg=TEAL, height=5).pack(fill="x")

# Previously-delayed banner
if PREV_DELAY:
    banner = tk.Frame(root, bg="#e0edf1", pady=6, padx=20)
    banner.pack(fill="x")
    tk.Label(banner, text=f"•  Previously delayed: {PREV_DELAY}",
             font=("Helvetica", 10, "bold"), bg="#e0edf1", fg="#2f6878",
             anchor="w").pack(fill="x")

# Campus label
campus_f = tk.Frame(root, bg=BG, padx=24, pady=10)
campus_f.pack(fill="x")
tk.Label(campus_f, text=f"CROSS CHURCH  •  {CAMPUS.upper()}",
         font=("Helvetica", 9, "bold"), bg=BG, fg=TEAL,
         letter_spacing=2).pack(anchor="w")

# Divider
tk.Frame(root, bg=BORD, height=1).pack(fill="x", padx=24)

# Body
body_f = tk.Frame(root, bg=BG, padx=24, pady=12)
body_f.pack(fill="x")
tk.Label(body_f, text="SCHEDULED RESTART",
         font=("Helvetica", 10, "bold"), bg=BG, fg=TEAL).pack()
tk.Label(body_f,
         text=f"{APP} will be force-quit.\nSave your work now. Restarting automatically\nif no action is taken.",
         font=("Helvetica", 11), bg=BG, fg=MUTE,
         justify="center").pack(pady=(4, 0))

# Countdown
cnt_f = tk.Frame(root, bg=BG)
cnt_f.pack()
tk.Label(cnt_f, text="TIME REMAINING", font=("Helvetica", 8, "bold"),
         bg=BG, fg="#aaa89e").pack()
clbl = tk.Label(cnt_f, text="2:00", font=("Helvetica", 48, "bold"), bg=BG, fg=FG)
clbl.pack()

# Buttons
btn_f = tk.Frame(root, bg=BG, padx=24, pady=14)
btn_f.pack(fill="x")
bs = dict(font=("Helvetica", 11, "bold"), padx=12, pady=7, relief="flat", cursor="hand2", bd=0)
tk.Button(btn_f, text="Delay 10 min", bg=BTN, fg="#4a4a42", activebackground="#cac8be",
          command=lambda: choose(1), **bs).pack(side="left", padx=(0, 8))
tk.Button(btn_f, text="Delay 1 hr",   bg=BTN, fg="#4a4a42", activebackground="#cac8be",
          command=lambda: choose(2), **bs).pack(side="left")
tk.Button(btn_f, text="Restart Now",  bg=TEAL, fg="white", activebackground="#38687a",
          command=lambda: choose(0), **bs).pack(side="right")

root.after(1000, tick)
root.mainloop()
sys.exit(pick[0] if pick[0] is not None else 0)
PYEOF

    PYTHON=$(command -v python3 || echo /usr/bin/python3)
    "$PYTHON" "$TMPPY" "$APP_NAME" "$CAMPUS" "$PREV_DELAY"
    local EXIT_CODE=$?
    rm -f "$TMPPY"
    echo $EXIT_CODE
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
            osascript -e "display notification \"Restart delayed 10 minutes. Dialog will return automatically.\" with title \"Restart Delayed\""
            sleep 600
            ;;
        2)
            PREV_DELAY="1 hr"
            osascript -e "display notification \"Restart delayed 1 hour. Dialog will return automatically.\" with title \"Restart Delayed\""
            sleep 3600
            ;;
        *)
            # Restart Now or timer expired
            do_restart
            break
            ;;
    esac
done
