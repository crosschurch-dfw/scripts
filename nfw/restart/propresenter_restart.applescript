-- NFW ProPresenter Computer - Scheduled Restart
property campusTitle : "CROSS CHURCH - NORTH FORT WORTH"

on doRestart(lockFile)
    do shell script "rm -f " & quoted form of lockFile
    display notification "Restarting now..." with title "Restarting" sound name "Basso"
    delay 2
    try
        tell application "ProPresenter" to quit
    end try
    delay 4
    do shell script "killall -9 ProPresenter 2>/dev/null; true"
    tell application "System Events" to restart
end doRestart

on run
    set lockFile to (POSIX path of (path to home folder)) & "Documents/Scripts/.nfw_propresenter_restart.lock"
    set dialogBin to (POSIX path of (path to me)) & "Contents/Resources/restart_dialog"

    -- Prevent multiple instances
    try
        set lockExists to do shell script "test -f " & quoted form of lockFile & " && echo yes || echo no"
        if lockExists is "yes" then
            display alert "Restart Already Scheduled" message "A restart countdown is already running in the background." as warning
            return
        end if
    end try
    do shell script "touch " & quoted form of lockFile

    set prevDelay to ""

    repeat
        -- Start countdown notifications in background
        set notifCmd to "( sleep 60 && osascript -e 'display notification \"1 minute until restart - save your ProPresenter show now\" with title \"Restart Warning\" sound name \"Basso\"'; sleep 30 && osascript -e 'display notification \"30 seconds until restart\" with title \"Restart Warning\" sound name \"Basso\"'; sleep 20 && osascript -e 'display notification \"10 seconds until restart\" with title \"Restart Warning\" sound name \"Basso\"' ) & echo $!"
        set notifPID to do shell script notifCmd

        -- Show custom dialog, capture choice (0=restart, 1=delay10, 2=delay1hr)
        set choiceStr to do shell script quoted form of dialogBin & " " & quoted form of "ProPresenter" & " " & quoted form of "CROSS CHURCH  •  NORTH FORT WORTH" & " " & quoted form of prevDelay

        -- Kill background notifications
        do shell script "kill " & notifPID & " 2>/dev/null; true"

        if choiceStr is "1" then
            set prevDelay to "10 min"
            display notification "Restart delayed 10 minutes. Dialog will return automatically." with title "Restart Delayed"
            delay 600
        else if choiceStr is "2" then
            set prevDelay to "1 hr"
            display notification "Restart delayed 1 hour. Dialog will return automatically." with title "Restart Delayed"
            delay 3600
        else
            doRestart(lockFile)
            exit repeat
        end if
    end repeat

    do shell script "rm -f " & quoted form of lockFile
end run
