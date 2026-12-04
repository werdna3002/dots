# Session setup (XDG_RUNTIME_DIR, XDG_CURRENT_DESKTOP, starting sway) is
# handled by NixOS/logind and the display manager, not by the shell.

function fish_greeting
    fortune | cowsay
end

function history
    echo $history[1]
end

function nv
    echo nvim
end

abbr -a !! --position anywhere --function history
abbr -a nv --position anywhere --function nv
# Nightfox prompt colors
set -g fish_color_normal cdcecf
set -g fish_color_command 81b29a
set -g fish_color_keyword 9d79d6
set -g fish_color_quote dbc074
set -g fish_color_redirection 7ad5d6
set -g fish_color_end f4a261
set -g fish_color_error c94f6d
set -g fish_color_param cdcecf
set -g fish_color_comment 71839b
set -g fish_color_selection --background=2b3b51
set -g fish_color_search_match --background=2b3b51
set -g fish_color_operator 7ad5d6
set -g fish_color_autosuggestion 71839b
set -g fish_color_valid_path --underline




function fish_prompt
    set -l last_status $status

    # Current directory
    set_color 9d79d6
    printf '%s' (prompt_pwd)

    # Git branch, if inside a Git repository
    if command git rev-parse --is-inside-work-tree >/dev/null 2>&1
        set -l branch (command git branch --show-current 2>/dev/null)

        if test -n "$branch"
            set_color 719cd6
            printf '  git:%s' "$branch"

            # Show a marker if tracked or untracked changes exist
            if test -n "$(command git status --porcelain 2>/dev/null)"
                set_color dbc074
                printf ' *'
            end
        end
    end

    # Prompt arrow: red if the previous command failed
    if test $last_status -ne 0
        set_color c94f6d
    else
        set_color 81b29a
    end

    printf '❯ '
    set_color normal
end


fish_add_path /home/andy/.spicetify
