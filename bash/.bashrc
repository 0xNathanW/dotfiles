# Guard: bails if non-interactive.
case $- in
    *i*) ;;
      *) return ;;
esac

# Load system-wide bashrc.
for f in /etc/bashrc /etc/bash.bashrc; do
    [ -f "$f" ] && . "$f" && break
done

# PATH
pathadd() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) [ -d "$1" ] && PATH="$1:$PATH" ;;
    esac
}
pathadd "$HOME/.local/bin"
pathadd "$HOME/bin"
export PATH

# Aliases
alias grep='grep --color=auto'
alias lg='lazygit'
alias todo='hx ~/Documents/todo.md'
alias ls='ls --color=auto'

# Default editor
if command -v hx >/dev/null 2>&1; then
    export EDITOR=hx VISUAL=hx
else
    export EDITOR=vi VISUAL=vi
fi

# Prompt
PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '

# Pyenv
if [ -d "$HOME/.pyenv" ]; then
    export PYENV_ROOT="$HOME/.pyenv"
    pathadd "$PYENV_ROOT/bin"
    command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init - bash)"
fi

# Cargo
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Machine-local overrides
[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"

# Zellij auto-start
if command -v zellij >/dev/null 2>&1 \
   && [ -t 0 ] && [ -z "$ZELLIJ" ] && [ "$TERM" != "linux" ] \
   && [ "$TERM" != "dumb" ]; then
    zellij attach -c
fi
