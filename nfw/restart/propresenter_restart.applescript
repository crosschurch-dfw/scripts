-- NFW ProPresenter Computer - Scheduled Restart
property campusTitle : "CROSS CHURCH - NORTH FORT WORTH"

on doRestart(lockFile)
    do shell script "rm -f " & lockFile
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
        set notifCmd to "( sleep 60 && osascript -e 'display notification \"1 minute until restart - save your ProPresenter show now\" with title \"Restart Warning\" sound name \"Basso\"'; sleep 30 && osascript -e 'display notification \"30 seconds until restart\" with title \"Restart Warning\" sound name \"Basso\"'; sleep 20 && osascript -e 'display notification \"10 seconds until restart\" with title \"Restart Warning\" sound name \"Basso\"' ) & echo $!"
        set notifPID to do shell script notifCmd

        set bodyText to "ProPresenter will be force-quit. Save your show now." & return & return & "Restarting automatically in 2 minutes if no action is taken."
        if prevDelay is not "" then
            set bodyText to "Previously delayed: " & prevDelay & return & return & bodyText
        end if

        set dialogResult to display dialog bodyText with title campusTitle buttons {"Delay 10 min", "Delay 1 hr", "Restart Now"} default button "Restart Now" giving up after 120 with icon caution

        do shell script "kill " & notifPID & " 2>/dev/null; true"

        if gave up of dialogResult then
            doRestart(lockFile)
            exit repeat
        end if

        set btn to button returned of dialogResult

        if btn is "Delay 10 min" then
            set prevDelay to "10 min"
            display notification "Restart delayed 10 minutes. Dialog will return automatically." with title "Restart Delayed"
            delay 600
        else if btn is "Delay 1 hr" then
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
