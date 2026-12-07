#!/bin/bash

osascript <<'EOF'
tell application "Google Chrome"
    activate
    open location "https://app.withkaleo.com/cross-church-dfw"
    delay 6
    execute front window's active tab javascript "
        (function clickWhenReady() {
            var btn = document.querySelector('button[aria-label=\"Start streaming\"]');
            if (btn) {
                btn.click();
            } else {
                setTimeout(clickWhenReady, 500);
            }
        })();
    "
end tell
EOF
