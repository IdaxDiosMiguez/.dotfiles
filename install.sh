#!/bin/sh

set -eu

REPO_URL="https://github.com/IdaxDiosMiguez/.dotfiles.git"
REPO_ROOT="$HOME/.dotfiles"

SUDO=""

UPDATED=0
PM=""
MODE=""
SAVED_TTY=""

PKG_DEPENDENCIES="
    git
    zsh
    fastfetch
    kitty|full
    hyprland|full
    hyprpaper|full
    hypridle|full
    hyprlock|full
"

GIT_DEPENDENCIES="
    $REPO_URL|$REPO_ROOT
    https://github.com/ohmyzsh/ohmyzsh.git|$HOME/.oh-my-zsh
    https://github.com/zsh-users/zsh-autosuggestions.git|$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions
    https://github.com/zsh-users/zsh-syntax-highlighting.git|$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
"

LINKS="
    zsh/.zshrc|$HOME/.zshrc
    fastfetch|$HOME/.config/fastfetch
    kitty|$HOME/.config/kitty|full
    hypr|$HOME/.config/hypr|full
"

has() { command -v "$1" >/dev/null 2>&1; }
warn() { printf '%s\n' "$*" >&2; }
die() { warn "❌ $*"; exit 1; }
trim() { printf '%s' "${1#"${1%%[![:space:]]*}"}"; }

if [ "$(id -u)" -ne 0 ]; then
    if has sudo; then
        SUDO="sudo"
    elif has doas; then
        SUDO="doas"
    fi
fi

wanted() {
    [ -z "$1" ] || [ "$1" = "$MODE" ]
}

restore_tty() {
    [ -n "$SAVED_TTY" ] && stty "$SAVED_TTY" </dev/tty 2>/dev/null
    SAVED_TTY=""
    printf '\033[?25h' >/dev/tty
}

draw_option() {
    if [ "$MODE" = "$1" ]; then
        printf "\r\033[K \033[1;36m❯ (•) %-8s\033[0m \033[2m%s\033[0m\n" "$1" "$2"
    else
        printf "\r\033[K   ( ) %-8s \033[2m%s\033[0m\n" "$1" "$2"
    fi
}

draw_menu() {
    {
        draw_option minimal "Only zsh + Oh My Zsh "
        draw_option full    "All dotfiles"
    } >/dev/tty
}

read_key() {
    k=$(dd bs=1 count=1 2>/dev/null </dev/tty) || { echo quit; return; }
    case "$k" in
        "$ESC")
            rest=$(dd bs=1 count=2 2>/dev/null </dev/tty)
            case "$rest" in
                "[A"|"OA"|"[B"|"OB") echo switch ;;
                *)                   echo other ;;
            esac ;;
        k|K|j|J|" ") echo switch ;;
        "")          echo enter ;;
        q|Q)         echo quit ;;
        *)           echo other ;;
    esac
}

menu() {
    if [ -n "${WAYLAND_DISPLAY:-}" ] || [ -n "${DISPLAY:-}" ]; then
        MODE="full"
    else
        MODE="minimal"
    fi

    if ! { stty -g </dev/tty; } >/dev/null 2>&1; then
        echo "ℹ️  No terminal for the menu; doing a minimal install."
        MODE="minimal"
        return 0
    fi

    ESC=$(printf '\033')
    SAVED_TTY=$(stty -g </dev/tty)
    trap 'restore_tty; echo; exit 130' INT TERM
    stty -icanon -echo min 1 time 0 </dev/tty
    printf '\033[?25l' >/dev/tty

    printf '\n\033[1m  Dotfiles installer\033[0m\n  Choose the type of install:\n\n' >/dev/tty
    draw_menu
    printf '\n  \033[2m↑/↓ choose · enter install · q quit\033[0m' >/dev/tty

    while :; do
        case "$(read_key)" in
            switch)
                if [ "$MODE" = full ]; then MODE="minimal"; else MODE="full"; fi ;;
            enter) break ;;
            quit)  restore_tty; printf '\n\nCancelled.\n'; exit 0 ;;
            *)     continue ;;
        esac
        printf '\r\033[3A' >/dev/tty
        draw_menu
        printf '\n' >/dev/tty
    done

    restore_tty
    trap - INT TERM
    printf '\n\n📦 %s install\n\n' "$MODE" >/dev/tty
}

detect_pkg_manager() {
    for pm in pacman apt-get dnf yum zypper xbps-install apk emerge eopkg brew; do
        if has "$pm"; then
            PM="$pm"
            return 0
        fi
    done

    die "No supported package manager found. Install manually:$1"
}

as_root() {
    if [ "$PM" = "brew" ] || [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif [ -n "$SUDO" ]; then
        $SUDO "$@"
    else
        die "Need root to install packages, but neither sudo nor doas is available."
    fi
}

pkg_refresh() {
    [ "$UPDATED" -eq 1 ] && return 0
    UPDATED=1
    case "$PM" in
        apt-get) as_root apt-get update ;;
        apk)     as_root apk update ;;
        xbps-install) as_root xbps-install -S ;;
        *) : ;;
    esac
}

pkg_install() {
    case "$PM" in
        pacman)       as_root pacman -S --needed --noconfirm "$@" ;;
        apt-get)      as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@" ;;
        dnf)          as_root dnf install -y "$@" ;;
        yum)          as_root yum install -y "$@" ;;
        zypper)       as_root zypper --non-interactive install "$@" ;;
        xbps-install) as_root xbps-install -y "$@" ;;
        apk)          as_root apk add "$@" ;;
        emerge)       as_root emerge --noreplace "$@" ;;
        eopkg)        as_root eopkg install -y "$@" ;;
        brew)         brew install "$@" ;;
    esac
}

install_dependencies() {
    missing=""

    while IFS='|' read -r pkg tag; do
        pkg=$(trim "$pkg")
        [ -z "$pkg" ] && continue
        wanted "$tag" || continue
        if has "$pkg"; then
            echo "✅ $pkg is already installed."
        else
            missing="$missing $pkg"
        fi
    done <<EOF
$PKG_DEPENDENCIES
EOF

    [ -z "$missing" ] && return 0

    detect_pkg_manager "$missing"
    pkg_refresh
    echo "📦 Installing:$missing"

    if ! pkg_install $missing; then
        warn "⚠️  Bulk install failed, retrying packages one by one..."
        for pkg in $missing; do
            pkg_install "$pkg" || warn "⚠️  Could not install '$pkg' — install it manually."
        done
    fi

    has git || die "git is required but could not be installed."
    has zsh || die "zsh is required but could not be installed."
}

install_git_dependencies() {
    while IFS='|' read -r url dest tag; do
        url=$(trim "$url")
        [ -z "$url" ] && continue
        wanted "$tag" || continue
        if [ -d "$dest/.git" ]; then
            echo "🔄 Updating $dest"
            git -C "$dest" pull --ff-only --quiet </dev/null \
                || warn "⚠️  Couldn't update $dest (local changes?)"
        else
            echo "📥 Cloning into $dest"
            mkdir -p "$(dirname "$dest")"
            git clone --depth 1 --quiet "$url" "$dest" </dev/null
        fi
    done <<EOF
$GIT_DEPENDENCIES
EOF
}

link_files() {
    while IFS='|' read -r src dest tag; do
        src=$(trim "$src")
        [ -z "$src" ] && continue
        wanted "$tag" || continue
        src="$REPO_ROOT/$src"

        if [ ! -e "$src" ]; then
            warn "⚠️  $src doesn't exist in the repo yet, skipping."
            continue
        fi

        if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
            echo "✅ $dest already linked"
            continue
        fi

        if [ -e "$dest" ] && [ ! -L "$dest" ]; then
            case "$dest" in
                ""|/|"$HOME"|"$HOME/"|"$HOME/.config"|"$HOME/.config/")
                    die "Refusing to delete $dest" ;;
            esac
            rm -rf "$dest"
            echo "🗑️  Removed $dest"
        fi

        mkdir -p "$(dirname "$dest")"
        ln -sfn "$src" "$dest"
        echo "🔗 $dest → $src"
    done <<EOF
$LINKS
EOF
}

set_default_shell() {
    zsh_path="$(command -v zsh)"
    [ "${SHELL:-}" = "$zsh_path" ] && return 0

    if ! grep -qxF "$zsh_path" /etc/shells 2>/dev/null; then
        echo "$zsh_path" | as_root tee -a /etc/shells >/dev/null \
            || warn "⚠️  Couldn't add $zsh_path to /etc/shells"
    fi

    if has chsh; then
        if { : </dev/tty; } 2>/dev/null; then
            chsh -s "$zsh_path" </dev/tty || warn "⚠️  Couldn't change shell; run: chsh -s $zsh_path"
        else
            chsh -s "$zsh_path" || warn "⚠️  Couldn't change shell; run: chsh -s $zsh_path"
        fi
    else
        warn "⚠️  chsh not found; set your login shell to $zsh_path manually."
    fi
}

main() {
    menu
    install_dependencies
    install_git_dependencies
    link_files
    set_default_shell
    printf '\n✅ Done! Restart your shell to see changes!\n\n'
}

main
