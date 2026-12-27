function fzf_path_complete
    set -l token (commandline -t)
    test -n "$token"; or return
    set -l expanded (string unescape -- "$token")
    test -n "$expanded"; or return
    # Expand only a leading home shorthand; never evaluate shell code.
    if string match -q '~/*' -- "$expanded"
        set expanded "$HOME/"(string sub -s 3 -- "$expanded")
    else if test "$expanded" = '~'
        set expanded "$HOME"
    end
    test -d "$expanded"; or return
    set -l choice (fd --hidden --no-ignore --exclude .git --print0 . "$expanded" | fzf --read0 --print0 | string split0)
    test -n "$choice"; or return
    commandline -t -- (string escape -- "$choice")
end
