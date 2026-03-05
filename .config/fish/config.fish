# source ~/.config/fish/themes/kanagawa-dragon.fish
# Disable greeting
set -g fish_greeting

fish_ssh_agent

# Directories
alias l='eza -lh  --icons=auto' # long list
alias ls='eza -1   --icons=auto' # short list
alias ll='eza -lha --icons=auto --sort=name --group-directories-first' # long list all
alias ld='eza -lhD --icons=auto' # long list dirs
alias lt='eza --icons=auto --tree' # list folder as tree

# Handy change dir shortcuts
abbr .. 'zoxide ..'
abbr ... 'zoxide ../..'
abbr .3 'zoxide ../../..'
abbr .4 'zoxide ../../../..'
abbr .5 'zoxide ../../../../..'

# Always mkdir a path
abbr mkdir 'mkdir -p'

set --export PATH \
    $HOME/.bun/bin \
    $HOME/go/bin \
    $HOME/.cargo/bin \
    $HOME/.nvm/versions/node/v24.12.0/bin \
    /opt/homebrew/bin \
    /opt/homebrew/sbin \
    /usr/local/go/bin \
    /usr/local/bin \
    /usr/bin \
    /usr/sbin \
    /bin \
    /sbin \
    /opt/homebrew/opt/postgresql@18/bin:$PATH

set --export JAVA_HOME /Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home

set --export ANDROID_HOME $HOME/Library/Android/sdk

set -gx PATH $ANDROID_HOME/emulator $PATH
set -gx PATH $ANDROID_HOME/tools $PATH
set -gx PATH $ANDROID_HOME/tools/bin $PATH
set -gx PATH $ANDROID_HOME/platform-tools $PATH

set -gx CPPFLAGS -I/opt/homebrew/opt/openjdk/include

set --export XDG_CONFIG_HOME \
    $HOME/.config

set -x PATH $HOME/bin $PATH
set -x DOCKER_HOST unix://$XDG_RUNTIME_DIR/docker.sock

# Init in background
function init_background --on-event fish_prompt
    starship init fish | source &
end

if status --is-interactive && type -q fastfetch
    fastfetch
end

# # Added by OrbStack: command-line tools and integration
# # This won't be added again if you remove it.
# source ~/.orbstack/shell/init2.fish 2>/dev/null || :

zoxide init fish | source

# pnpm
set -gx PNPM_HOME /Users/sudarsh/Library/pnpm
if not string match -q -- $PNPM_HOME $PATH
    set -gx PATH "$PNPM_HOME" $PATH
end
# pnpm end

function oc
    set base_name (basename (pwd))
    set path_hash (echo (pwd) | md5 | cut -c1-4)
    set session_name "$base_name-$path_hash"

    # Find available port starting from 4096
    function __oc_find_port
        set port 4096
        while test $port -lt 5096
            if not lsof -i :$port >/dev/null 2>&1
                echo $port
                return 0
            end
            set port (math $port + 1)
        end
        echo 4096
    end

    set oc_port (__oc_find_port)
    set -x OPENCODE_PORT $oc_port

    if set -q TMUX
        # Already inside tmux - just run with port
        opencode --port $oc_port $argv
    else
        # Create tmux session and run opencode
        set oc_cmd "OPENCODE_PORT=$oc_port opencode --port $oc_port $argv; exec fish"
        if tmux has-session -t "$session_name" 2>/dev/null
            tmux new-window -t "$session_name" -c (pwd) "$oc_cmd"
            tmux attach-session -t "$session_name"
        else
            tmux new-session -s "$session_name" -c (pwd) "$oc_cmd"
        end
    end

    functions -e __oc_find_port
end

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
if test -f /home/sudarsh/miniconda3/bin/conda
    eval /home/sudarsh/miniconda3/bin/conda "shell.fish" hook $argv | source
else
    if test -f "/home/sudarsh/miniconda3/etc/fish/conf.d/conda.fish"
        . "/home/sudarsh/miniconda3/etc/fish/conf.d/conda.fish"
    else
        set -x PATH /home/sudarsh/miniconda3/bin $PATH
    end
end
# <<< conda initialize <<<
