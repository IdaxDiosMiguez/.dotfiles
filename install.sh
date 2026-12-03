#!/usr/bin/env bash

set -euo pipefail

REPO_URL="https://github.com/IdaxDiosMiguez/.dotfiles.git"
REPO_ROOT="$HOME/.dotfiles"

SUDO=""
[ "$(id -u)" -ne 0 ] && SUDO="sudo"

PKG_DEPENDENCIES=(
    git
    zsh
    fastfetch
    kitty
)

GIT_DEPENDENCIES=(
    "$REPO_URL|$REPO_ROOT"
    "https://github.com/ohmyzsh/ohmyzsh.git|$HOME/.oh-my-zsh"
    "https://github.com/zsh-users/zsh-autosuggestions.git|$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
    "https://github.com/zsh-users/zsh-syntax-highlighting.git|$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
)

LINKS=(
    "zsh/.zshrc|$HOME/.zshrc"
    "kitty/kitty.conf|$HOME/.config/kitty/kitty.conf"
    "fastfetch/config.jsonc|$HOME/.config/fastfetch/config.jsonc"
)


get_pkg_installer() {
    if command -v pacman &>/dev/null; then
        PKG_INSTALL=($SUDO pacman -S --needed --noconfirm)

    elif command -v apt-get &>/dev/null; then
        $SUDO apt-get update
        PKG_INSTALL=($SUDO apt-get install -y)

    elif command -v dnf &>/dev/null; then
        PKG_INSTALL=($SUDO dnf install -y)

    elif command -v zypper &>/dev/null; then
        PKG_INSTALL=($SUDO zypper install -y)

    elif command -v xbps-install &>/dev/null; then
        PKG_INSTALL=($SUDO xbps-install -Sy)

    elif command -v apk &>/dev/null; then
        PKG_INSTALL=($SUDO apk add)

    elif command -v brew &>/dev/null; then
        PKG_INSTALL=(brew install)

    else
        echo "❌ No supported package manager found." >&2
        exit 1
    fi
}

install_dependencies() {
    local missing=()
    for pkg in "${PKG_DEPENDENCIES[@]}"; do
        if command -v "$pkg" &>/dev/null; then
            echo "✅ $pkg is already installed."

        else
            missing+=("$pkg")
        fi
    done

    if (( ${#missing[@]} > 0 )); then
        echo "📦 Installing: ${missing[*]}"
        "${PKG_INSTALL[@]}" "${missing[@]}"
    fi
}

install_git_dependencies() {
    local entry url dest
    for entry in "${GIT_DEPENDENCIES[@]}"; do
        IFS='|' read -r url dest <<< "$entry"
        if [ -d "$dest/.git" ]; then
            echo "🔄 Updating $dest"
            git -C "$dest" pull --ff-only --quiet
        else
            echo "📥 Cloning into $dest"
            git clone --depth 1 --quiet "$url" "$dest"
        fi
    done
}

link_files() {
    local entry src dest
    for entry in "${LINKS[@]}"; do
        IFS='|' read -r src dest <<< "$entry"
        src="$REPO_ROOT/$src"
        mkdir -p "$(dirname "$dest")"
        if [ -e "$dest" ] && [ ! -L "$dest" ]; then
            mv "$dest" "$dest.bak"
            echo "💾 Backed up $dest → $dest.bak"
        fi
        ln -sfn "$src" "$dest"
        echo "🔗 $dest → $src"
    done
}

set_default_shell() {
    local zsh_path
    zsh_path="$(command -v zsh)"
    [ "${SHELL:-}" = "$zsh_path" ] && return 0
    grep -qxF "$zsh_path" /etc/shells || echo "$zsh_path" | $SUDO tee -a /etc/shells >/dev/null
    chsh -s "$zsh_path" || echo "⚠️  Couldn't change shell; run: chsh -s $zsh_path"
}

main() {
    get_pkg_installer

    install_dependencies
    install_git_dependencies

    link_files

    set_default_shell

    echo "✅ Done! Restart your shell to see changes!"
}

main "$@"
