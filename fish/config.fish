if status is-interactive



  # Add existing executable directories without duplicating PATH entries.
  for dir in /opt/homebrew/bin /opt/homebrew/sbin ~/.local/bin ~/bin
    test -d $dir; and fish_add_path --global $dir
  end
  set -gx EDITOR nvim
  set -gx VISUAL nvim
  set -U fish_color_match red
  set -U fish_color_search_match green
  set -U fish_color_completion green
  set -U fish_color_command cyan
  set -U fish_color_param red
  # Set the default cursor shape for Fish (Emacs mode)
  set -g fish_cursor_default block # If you use vi-mode key bindings (e.g., `fish_vi_key_bindings`)
  # Set the cursor shape for insert mode
  set -g fish_cursor_insert block
  # Set the cursor shape for normal mode (often defaults to block anyway, but good to be explicit)
  set -g fish_cursor_normal block
  # Set the cursor shape for replace mode (if you use it)
  set -g fish_cursor_replace_one block
  set -g fish_cursor_replace block
  # Set the cursor shape for visual mode (if you use it)
  set -g fish_cursor_visual block

  # Does this work?
  fish_vi_key_bindings

  # FZF
  fzf --fish | source
  set -g FZF_CTRL_T_COMMAND "fd --type f --hidden --no-ignore --exclude .git --full-path ."
  function cdf
    set -l dir (fd --type d --hidden --exclude .git --print0 . | fzf --read0 --print0 | string split0)
    if test -n "$dir"
        cd -- "$dir"
    end
  end

  # History filtering belongs in Fish/Atuin history configuration.

  # Set ls colors, does this work?
  set -x LS_COLORS (vivid generate molokai)

  # 1password cli login
  alias ops='eval $(op signin)'

  # aliases
  alias c='clear'
  #alias a='atuin history list --cmd-only | fzf'
  alias g='git'
  alias i="cd ~/Library/Mobile\ Documents/com~apple~CloudDocs"
  alias b="cd ~/Library/Mobile\ Documents/iCloud~md~obsidian/Documents/ObsidianVault"
  alias le="eza --color=always | less -R"
  alias lg='eza -l --color=auto --group-directories-first --git-ignore --git'  # List respecting .gitignore
  alias fe='fend'
  alias ll='eza -l --color=auto --group-directories-first'
  alias la='eza -la --color=auto --group-directories-first --git'
  alias lt='eza -T --color=auto --group-directories-first'  # Tree view
  alias cp='cp -i'
  alias mv='mv -i'
  alias ls="eza"
  alias v='eza --color=always --long --git --icons=always --no-filesize --no-time --no-user --no-permissions'
  alias vv='eza -lha --color=always --long --git --icons=always --no-filesize --no-time --no-user --no-permissions'
  alias cleardns='sudo dscacheutil -flushcache; and sudo killall -HUP mDNSResponder'
  alias cpwd="pwd | pbcopy"
  alias ql='qlmanage -p'
  #alias z='zellij'
  alias pt='printf "%s\n" $PATH'

  function dl; cd ~/Downloads; end
  function dt; cd ~/Desktop; end
  function o; open $argv; end
  function e; exit; end
  function f; open -a Finder .; end
  function t; touch (date -I)-$argv; end
  function l; lsd -lFh; end
  function lr; lsd -tRFh; end
  function ldot; lsd -ld .*; end
  function lS; lsd -1FSsh; end
  function lsr; lsd -lARFh; end
  function lsn; lsd -1; end
  function bs; brew search $argv; end

  # reload the shell
  function reload; exec fish; end

  # Change dir after making dir
  function mcd; test (count $argv) -eq 1; or return 2; mkdir -p -- "$argv[1]"; and cd -- "$argv[1]"; end

  # FZF history search 
  function fh
    set -l choice (history --null | fzf --read0 --print0 | string split0)
    test -n "$choice"; and commandline --replace -- "$choice"
  end

  function fproc; killfzf $argv; end

  # Search chrome history
  function ch
      set cols (math $COLUMNS / 3)
      set sep '{::}'                  

      cp ~/Library/Application\ Support/Google/Chrome/Default/History /tmp/h

      sqlite3 -separator $sep /tmp/h \
          "select substr(title, 1, $cols), url
          from urls order by last_visit_time desc" |
          awk -F $sep '{printf "%-'$cols's \x1b[36m%s\x1b[m\n", $1, $2}' |
          fzf --ansi --multi | 
          sed 's#.*\(https*://\)#\1#' |
          xargs -o open   # Use -o to explicitly open URLs
  end

  # Colored man pages
  function man
  env \
      LESS_TERMCAP_mb=(printf "\e[1;31m") \
      LESS_TERMCAP_md=(printf "\e[1;31m") \
      LESS_TERMCAP_me=(printf "\e[0m") \
      LESS_TERMCAP_se=(printf "\e[0m") \
      LESS_TERMCAP_so=(printf "\e[1;44;33m") \
      LESS_TERMCAP_ue=(printf "\e[0m") \
      LESS_TERMCAP_us=(printf "\e[1;32m") \
          man $argv
  end

  # Reload only the current shell; other panes may contain unsaved input.
  function reload_all_fish
    echo 'Reloading this Fish shell. Run reload in other shells when ready.'
    exec fish
  end

  # Git commit all-in-one command
  function gcp
      read -l -P "Enter commit message: " msg
      git add . && git commit -m "$msg" && git push
  end

  function killfzf_root; killfzf --root; end

  function killfzf
    set -l row (ps -axo pid=,user=,comm= | fzf --header='Select a process to terminate (SIGTERM)' --preview='ps -p {1} -o pid,user,comm')
    test -n "$row"; or return
    set -l pid (string trim -- "$row" | string split -n ' ')[1]
    string match -qr '^[0-9]+$' -- "$pid"; or return 1
    read -l -P "Send SIGTERM to $row? [y/N] " answer
    test "$answer" = y; or return
    if contains -- --root $argv
      sudo kill -TERM "$pid"
    else
      kill -TERM "$pid"
    end
  end
end


# Added by Antigravity CLI installer
set -gx PATH "/Users/morpheus/.local/bin" $PATH
