function rex-reset --description 'Quit Rex, discard all local sessions, and reopen Rex'
    set -l worker "$__fish_config_dir/helpers/rex-reset.sh"
    set -l cli "$HOME/.local/bin/rex"
    if not test -x "$cli"; or not test -r "$worker"
        echo 'Cannot find the Rex CLI or reset script.' >&2
        return 1
    end
    set -l log "$HOME/Library/Logs/rex-reset"
    /opt/homebrew/bin/python3 -I -c '
import subprocess, sys
worker, cli, log = sys.argv[1:]
with open(log + ".log", "ab") as out, open(log + ".err", "ab") as err:
    subprocess.Popen(["/bin/sh", worker, cli, "--once"], start_new_session=True,
                     stdin=subprocess.DEVNULL, stdout=out, stderr=err)
' "$worker" "$cli" "$log"
    and echo "Local Rex reset started. Check $log.err if Rex does not reopen."
end
