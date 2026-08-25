[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"

# Get the aliases and functions
if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi

# User specific environment and startup programs
. "$HOME/.cargo/env"
