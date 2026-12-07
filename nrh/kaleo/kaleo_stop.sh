#!/bin/bash
osascript <<'EOF'
tell application "Google Chrome"
    activate
    set kTab to null
    repeat with w in windows
        repeat with t in tabs of w
            if URL of t contains "withkaleo.com" then
                set kTab to t
                set index of w to 1
                set active tab index of w to index of t
                exit repeat
            end if
        end repeat
        if kTab is not null then exit repeat
    end repeat
    if kTab is null then
        open location "https://app.withkaleo.com/cross-church-dfw"
        delay 6
    end if
    execute front window's active tab javascript "
        (function clickWhenReady() {
            var btn = document.querySelector('button[aria-label=\"Stop streaming\"]');
            if (btn) {
                btn.click();
            } else {
                setTimeout(clickWhenReady, 500);
            }
        })();
    "
end tell
EOF
