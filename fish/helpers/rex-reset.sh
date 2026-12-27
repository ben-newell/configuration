#!/bin/sh
[ "${2-}" = "--once" ] || exit 1
set -e
unset REX_SERVER REX_CLIENT
cd "$HOME"
osascript <<'APPLESCRIPT'
if application "Rex" is running then
    tell application "Rex" to quit
    repeat 100 times
        if not (application "Rex" is running) then exit repeat
        delay 0.1
    end repeat
    if application "Rex" is running then error "Rex did not quit. Reset cancelled."
end if
APPLESCRIPT
"$1" --autostart=false server stop --discard
open -a Rex
