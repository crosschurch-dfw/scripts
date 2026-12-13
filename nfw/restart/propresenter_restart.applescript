-- NFW ProPresenter Computer - Scheduled Restart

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

    -- Install/refresh restart_dialog.app into Application Support so macOS allows open -n
    set helperDir to (POSIX path of (path to application support folder from user domain)) & "CCDFW/"
    set dialogApp to helperDir & "restart_dialog.app"
    set bundledHelper to (POSIX path of (path to me)) & "Contents/Resources/restart_dialog.app"
    do shell script "mkdir -p " & quoted form of helperDir & " && rsync -a --delete " & quoted form of bundledHelper & "/ " & quoted form of dialogApp & " && xattr -r -d com.apple.quarantine " & quoted form of dialogApp & " 2>/dev/null; true"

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

        -- Unique result file for this invocation
        set resultFile to do shell script "mktemp /tmp/cc_restart_result.XXXXXX"
        do shell script "rm -f " & quoted form of resultFile

        -- Launch dialog as a proper app bundle — macOS gives it immediate window server access
        -- open -n forces a new instance even if one is already open
        do shell script "open -n " & quoted form of dialogApp & " --args " & quoted form of "ProPresenter" & " " & quoted form of "CROSS CHURCH  -  NORTH FORT WORTH" & " " & quoted form of prevDelay & " " & quoted form of resultFile

        -- Poll for result; delay 1 yields to event loop so this app stays responsive
        set choiceStr to ""
        repeat 150 times
            delay 1
            try
                set testResult to do shell script "[ -f " & quoted form of resultFile & " ] && cat " & quoted form of resultFile & " || echo ''"
                if testResult is "0" or testResult is "1" or testResult is "2" then
                    set choiceStr to testResult
                    exit repeat
                end if
            end try
        end repeat
        do shell script "rm -f " & quoted form of resultFile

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
