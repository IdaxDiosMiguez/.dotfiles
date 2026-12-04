export ZSH="$HOME/.oh-my-zsh"
export DOTNET_CLI_HOME="$XDG_CACHE_HOME"
export VIRTUAL_ENV_DISABLE_PROMPT=1

ZSH_CUSTOM="${XDG_CONFIG_HOME:-$HOME}/.dotfiles/zsh/omz"
ZSH_THEME="idaxdm"

plugins=(
    git
    sudo
	zsh-syntax-highlighting
	#zsh-autosuggestions
)

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=6'

source $ZSH/oh-my-zsh.sh

# Basic Commands
alias venv="source .venv/bin/activate"
alias ls='LC_ALL=C command ls -l --color=tty --group-directories-first --ignore="*pycache*"'
alias lsa='LC_ALL=C command ls -la --color=tty --group-directories-first'

# Custom commands
alias ff="fastfetch"
alias icat="kitten icat"
alias plex="QT_QPA_PLATFORM=xcb Plex & disown"

fastfetch
echo ""
