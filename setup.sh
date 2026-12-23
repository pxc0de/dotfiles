#!/usr/bin/env bash
set -euo pipefail

readonly REPO_URL=https://github.com/pxc0de/dotfiles.git

[[ "$(uname -s)" == Darwin ]] || { echo "setup.sh only supports macOS" >&2; exit 1; }

log() { printf '\033[0;34m==>\033[0m %s\n' "$*"; }
try() { "$@" || printf '\033[1;33mwarning:\033[0m %s failed, continuing\n' "$*" >&2; }

load_brew() {
    local prefix
    for prefix in /opt/homebrew /usr/local; do
        if [[ -x "$prefix/bin/brew" ]]; then
            eval "$("$prefix/bin/brew" shellenv)"
            return
        fi
    done
    return 1
}

sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
if ! load_brew; then
    log "Installing Homebrew and the Xcode Command Line Tools"
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    load_brew
fi

if [[ -z "${BASH_SOURCE[0]:-}" ]]; then
    if [[ -d "$HOME/dotfiles/.git" ]]; then
        try git -C "$HOME/dotfiles" pull --ff-only
    else
        git clone "$REPO_URL" "$HOME/dotfiles"
    fi
    exec bash "$HOME/dotfiles/setup.sh" </dev/tty
fi

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

ROLE_FILE="$HOME/.config/dotfiles/role"
SAVED_ROLE="$(cat "$ROLE_FILE" 2>/dev/null || true)"
ROLE=
until [[ "$ROLE" == main || "$ROLE" == headless || "$ROLE" == work ]]; do
    read -r -p "Is this Mac main, headless or work? [${SAVED_ROLE:-main/headless/work}] " ROLE
    ROLE="${ROLE:-$SAVED_ROLE}"
done
mkdir -p "$(dirname "$ROLE_FILE")"
echo "$ROLE" >"$ROLE_FILE"

setup_ssh_server() {
    local conf=/etc/ssh/sshd_config.d/000-keys-only.conf
    log "Allowing SSH logins with keys only"
    printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\n' | sudo tee "$conf" >/dev/null
    sudo ssh-keygen -A >/dev/null
    if ! sudo sshd -t; then
        sudo rm -f "$conf"
        echo "The SSH settings failed validation and were not applied" >&2
        exit 1
    fi
}

setup_firewall() {
    local fw=/usr/libexec/ApplicationFirewall/socketfilterfw
    log "Turning on the firewall and stealth mode"
    sudo "$fw" --setglobalstate on >/dev/null
    sudo "$fw" --setstealthmode on >/dev/null
}

setup_brew() {
    log "Installing and upgrading everything in the Brewfile"
    try brew update
    try brew bundle install --file "$REPO/Brewfile"
    try brew upgrade --greedy
}

create_ssh_key() {
    local key="$1" purpose="$2"
    mkdir -p -m 700 "$HOME/.ssh"
    [[ -f "$key" ]] && return
    log "Creating an SSH key for $purpose. Keychain remembers its passphrase"
    ssh-keygen -t ed25519 -C "$(id -un)@$(scutil --get LocalHostName)" -f "$key"
    ssh-add --apple-use-keychain "$key"
}

setup_github_ssh() {
    local key="$HOME/.ssh/id_ed25519"
    log "Setting up GitHub access over SSH"

    if ! gh auth status >/dev/null 2>&1; then
        gh auth login -h github.com -p ssh -s admin:public_key --skip-ssh-key -w
    elif [[ "$(gh auth status 2>&1)" != *admin:public_key* ]]; then
        gh auth refresh -h github.com -s admin:public_key
    fi

    create_ssh_key "$key" GitHub

    if [[ "$(gh ssh-key list 2>/dev/null)" != *"$(cut -d' ' -f2 "$key.pub")"* ]]; then
        gh ssh-key add "$key.pub" --title "$(scutil --get ComputerName)"
    fi

    if ! grep -qs '^github.com ' "$HOME/.ssh/known_hosts"; then
        gh api meta --jq '.ssh_keys[] | "github.com " + .' >>"$HOME/.ssh/known_hosts"
    fi

    local origin
    origin="$(git -C "$REPO" remote get-url origin)"
    if [[ "$origin" =~ ^https://github\.com/(.+)$ ]]; then
        git -C "$REPO" remote set-url origin "git@github.com:${BASH_REMATCH[1]%.git}.git"
    fi
}

link_dotfiles() {
    local dir rel target
    log "Linking dotfiles"
    # Folders that tools write their own files into. Created first so stow
    # links the files inside them, not the whole folder into this repo.
    mkdir -p "$HOME/.config/git" "$HOME/.config/amp" "$HOME/.local/bin"
    mkdir -p -m 700 "$HOME/.ssh"
    for dir in "$REPO"/dotfiles/*/; do
        [[ "$ROLE" == work ]] && [[ "$dir" == */ssh/ ]] && continue
        while IFS= read -r rel; do
            target="$HOME/$rel"
            if [[ -e "$target" || -L "$target" ]] && [[ "$(realpath "$target" 2>/dev/null)" != "$(realpath "$dir$rel")" ]]; then
                log "Moving $target to $target.bak"
                mv "$target" "$target.bak"
            fi
        done < <(cd "$dir" && find . -type f | sed 's|^\./||')
        stow -R -t "$HOME" -d "$REPO/dotfiles" "$(basename "$dir")"
    done
}

install_ghostty_terminfo() {
    TERMINFO=/Applications/Ghostty.app/Contents/Resources/terminfo infocmp -x xterm-ghostty |
        tic -x -o "$HOME/.terminfo" - 2>/dev/null
}

setup_headless() {
    setup_ssh_server
    setup_github_ssh

    log "Installing Ghostty's terminfo for SSH sessions from the main Mac"
    try install_ghostty_terminfo

    log "Keeping the Mac awake and restarting it after a power failure"
    try sudo pmset -a sleep 0 disksleep 0 autorestart 1
}

setup_main() {
    setup_ssh_server
    setup_github_ssh
    create_ssh_key "$HOME/.ssh/mac" "SSH into the headless Mac"
}

# Homebrew has no tflint formula, so install the release binary. The release
# checksums catch a corrupt download, not a tampered release.
install_tflint() {
    local arch asset base tag tmp
    case "$(uname -m)" in
        arm64) arch=arm64 ;;
        x86_64) arch=amd64 ;;
        *) echo "tflint: unsupported CPU $(uname -m)" >&2; return 1 ;;
    esac
    asset="tflint_darwin_${arch}.zip"
    base=https://github.com/terraform-linters/tflint/releases/latest/download

    tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/terraform-linters/tflint/releases/latest)" || return 1
    tag="${tag##*/}"
    [[ "$tag" == v* ]] || { echo "tflint: could not read the latest release tag from $tag" >&2; return 1; }
    if [[ "$("$HOME/.local/bin/tflint" --version 2>/dev/null | head -1)" == *" ${tag#v}" ]]; then
        return 0
    fi

    tmp="$(mktemp -d)"
    # The steps are chained with && because set -e does not apply inside a
    # subshell that is part of an if condition.
    if ! (
        set -o pipefail
        cd "$tmp" &&
            curl -fsSLO "$base/$asset" &&
            curl -fsSLO "$base/checksums.txt" &&
            grep -F "  $asset" checksums.txt | shasum -a 256 -c - &&
            unzip -q "$asset" tflint &&
            mkdir -p "$HOME/.local/bin" &&
            install -m 0755 tflint "$HOME/.local/bin/tflint"
    ); then
        rm -rf "$tmp"
        echo "tflint: install failed" >&2
        return 1
    fi
    rm -rf "$tmp"
}

# The Amp, Pi and Antigravity CLIs ship their own installers and updaters.
install_amp() {
    [[ -x "$HOME/.amp/bin/amp" ]] && return 0
    curl -fsSL https://ampcode.com/install.sh | bash
}

install_pi() {
    if [[ -x "$HOME/.pi/agent/bin/pi" ]]; then
        "$HOME/.pi/agent/bin/pi" update
        return
    fi
    curl -fsSL https://pi.dev/install.sh | sh
}

install_agy() {
    [[ -x "$HOME/.local/bin/agy" ]] && return 0
    curl -fsSL https://antigravity.google/cli/install.sh | bash
}

# The work identity and GitHub org stay on the Mac, out of this public repo.
# The git config includes the file for repos under ~/code/work/, and the git
# hooks read it.
setup_work_identity() {
    local file="$HOME/.config/git/work" name="" email="" org=""
    [[ -f "$file" ]] && return 0
    log "Setting the git identity for repos under ~/code/work/"
    until [[ -n "$name" ]]; do read -r -p "Name for work commits: " name; done
    until [[ "$email" == *@* ]]; do read -r -p "Email for work commits: " email; done
    until [[ -n "$org" ]]; do read -r -p "Work GitHub org: " org; done
    mkdir -p "$(dirname "$file")"
    git config --file "$file" user.name "$name"
    git config --file "$file" user.email "$email"
    git config --file "$file" work.org "$org"
}

setup_work() {
    setup_work_identity

    log "Installing TFLint"
    try install_tflint

    log "Installing the Amp, Pi and Antigravity CLIs"
    try install_amp
    try install_pi
    try install_agy

    # eggroll-api pins Python 3.14 in .python-version
    log "Installing Python 3.14 with uv"
    try uv python install 3.14
}

# git reads ~/.gitconfig after ~/.config/git/config, so an identity or hook
# setting there would quietly override the linked one.
check_legacy_gitconfig() {
    local file="$HOME/.gitconfig"
    [[ -f "$file" ]] || return 0
    if git config --file "$file" --get-regexp '^(user\.|core\.hookspath|includeif\.)' >/dev/null; then
        printf '\033[1;33mwarning:\033[0m %s sets user, core.hooksPath or includeIf, which override ~/.config/git/config. Move them out of it.\n' "$file" >&2
    fi
}

setup_user() {
    link_dotfiles
    check_legacy_gitconfig

    # A real file, not a link: Amp records approved MCP servers in it, and
    # their names must not reach this public repo.
    local amp="$HOME/.config/amp/settings.json"
    if [[ ! -e "$amp" ]]; then
        rm -f "$amp"
        mkdir -p "$(dirname "$amp")"
        cp "$REPO/templates/amp-settings.json" "$amp"
    fi

    log "Linking the global agent skills and instructions"
    try "$REPO/dotfiles/bin/.local/bin/agents-sync" "$HOME"

    log "Installing and updating the Rust toolchain"
    try "$HOMEBREW_PREFIX/opt/rustup/bin/rustup" default stable
    try "$HOMEBREW_PREFIX/opt/rustup/bin/rustup" update

    log "Installing and updating tmux plugins"
    try "$HOMEBREW_PREFIX/opt/tpm/share/tpm/bin/install_plugins"
    try "$HOMEBREW_PREFIX/opt/tpm/share/tpm/bin/update_plugins" all

    log "Installing and updating Neovim plugins"
    try nvim --headless "+Lazy! sync" +qa
}

try setup_firewall
setup_brew
case "$ROLE" in
    main) setup_main ;;
    headless) setup_headless ;;
    work) setup_work ;;
esac
setup_user

log "Applying macOS defaults"
try bash "$REPO/macos.sh"

log "Done. Log out and back in so every setting takes effect. Commit lazy-lock.json if it changed"
