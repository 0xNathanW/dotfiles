# Load system-wide bashrc
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
elif [ -f /etc/bash.bashrc ]; then
    . /etc/bash.bashrc
fi

# Aliases
alias grep='grep --color=auto'
alias lg='lazygit'
alias todo='hx ~/Documents/todo.md'
alias ls='ls --color=auto'

# Default editor
export EDITOR=hx
export VISUAL=hx

# PATH
export PATH="$HOME/.local/bin:$PATH"

# Prompt
PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '

# Pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - bash)"

# Cargo
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

# Zellij auto-start
if command -v zellij >/dev/null 2>&1; then
    if [ -z "$ZELLIJ" ]; then
        zellij attach -c
    fi
fi
