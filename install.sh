#!/usr/bin/env bash

set -Eeuo pipefail

usage() {
    cat <<'EOF'
Usage: ./install.sh [--dry-run]

Install missing programs used by this dotfiles repository.

Options:
  -n, --dry-run  Report what would be installed without changing the system
  -h, --help     Show this help
EOF
}

dry_run=false

# Arg checking.
case "${1:-}" in

    "") ;;

    --dry-run) dry_run=true ;;

    -h|--help)
        usage
        exit 0
        ;;

    *)
        usage
        exit 2
        ;;
esac

# Ensure the OS is fedora
if [[ ! -r /etc/os-release ]]; then
    printf 'Unable to identify this operating system.\n' >&2
    exit 1
fi
# shellcheck disable=SC1091
. /etc/os-release
if [[ "${ID:-}" != fedora ]]; then
    printf 'This installer currently supports Fedora only (found %s).\n' "${ID:-unknown}" >&2
    exit 1
fi

run_as_root() {
    if (( EUID == 0 )); then
        # Effective user is root.
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        printf 'sudo is required to install system packages.\n' >&2
        exit 1
    fi
}

repo_enabled() {
    dnf -q repolist --enabled 2>/dev/null | grep -Fq "$1"
}

declare -a missing_packages=()
declare -a missing_programs=()
declare -A queued_packages=()

queue_package() {
    local command=$1
    local package=$2

    if command -v "$command" >/dev/null 2>&1; then
        return
    fi

    missing_programs+=("$command (Fedora package: $package)")
    if [[ -z "${queued_packages[$package]:-}" ]]; then
        missing_packages+=("$package")
        queued_packages[$package]=1
    fi
}

# command|Fedora package
while IFS='|' read -r command package; do
    queue_package "$command" "$package"
done <<'EOF'
btop|btop
git|git
hx|helix
lazygit|lazygit
wl-copy|wl-clipboard
jq|jq
stow|stow
EOF

install_zellij=false
if ! command -v zellij >/dev/null 2>&1; then
    install_zellij=true
    missing_programs+=("zellij (Cargo package)")
    if ! command -v cargo >/dev/null 2>&1 && [[ -z "${queued_packages[cargo]:-}" ]]; then
        missing_packages+=("cargo")
        queued_packages[cargo]=1
    fi
fi

if (( ${#missing_programs[@]} == 0 )); then
    printf 'All configured programs are already installed.\n'
    exit 0
fi

printf 'Missing programs:\n'
printf '  - %s\n' "${missing_programs[@]}"

if [[ "$dry_run" == true ]]; then
    if command -v lazygit >/dev/null 2>&1 || repo_enabled 'copr.fedorainfracloud.org:dejan:lazygit'; then
        :
    else
        printf '\nWould enable COPR: dejan/lazygit\n'
    fi
    printf '\nDry run; no changes made.\n'
    exit 0
fi

# LazyGit is distributed through a Fedora COPR.
if ! command -v lazygit >/dev/null 2>&1 \
    && ! repo_enabled 'copr.fedorainfracloud.org:dejan:lazygit'; then
    run_as_root dnf -y copr enable dejan/lazygit
fi

if (( ${#missing_packages[@]} > 0 )); then
    run_as_root dnf install -y "${missing_packages[@]}"
fi

if [[ "$install_zellij" == true ]]; then
    hash -r
    cargo install --locked --root "$HOME/.local" zellij
fi

printf '\nInstallation complete.\n'
