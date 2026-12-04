# idaxdm-git.zsh-theme
#
# In comparison to the normal theme,
# this checks on changed files for the git part
# making it slower due to local repository checks
# comparing every file to the latest changes (everytime)
#
# ╭─user@host in (venv) ~/repo  branch  subdir                ✘⚡⚙
# ╰─λ
#

: ${IDAX_FG:='#7d956d'}
: ${IDAX_GIT_FG:='#e5c07b'}
: ${IDAX_VENV_FG:='#6ea8c4'}
: ${IDAX_SEP:=$''}
: ${IDAX_STAGED:='+'}
: ${IDAX_UNSTAGED:='*'}

_idax_distro=$(. /etc/os-release 2>/dev/null && printf '%s' "${ID:-}")
if [[ $_idax_distro == debian && -r /proc/device-tree/model && $(</proc/device-tree/model) == *'Raspberry Pi'* ]]; then
    _idax_distro=raspbian
fi
: ${_idax_distro:=%m}

_idax_esc() { REPLY=${1//\%/%%} }


_idax_git() {
    local info gitdir line head oid ab mode unstaged staged char=$''

    info=$(command git rev-parse --show-toplevel --absolute-git-dir 2>/dev/null) || return 1
    git_root=${info%%$'\n'*}
    gitdir=${info##*$'\n'}

    for line in "${(@f)$(command git status --porcelain=v2 --branch --untracked-files=no 2>/dev/null)}"; do
        case $line in
        '# branch.oid '*)  oid=${line##* } ;;
        '# branch.head '*) head=${line##* } ;;
        '# branch.ab '*)   ab=${line#\# branch.ab } ;;
        '1 '*|'2 '*)
            [[ ${line[3]} != . ]] && staged=$IDAX_STAGED
            [[ ${line[4]} != . ]] && unstaged=$IDAX_UNSTAGED
            ;;
        'u '*) unstaged=$IDAX_UNSTAGED ;;
        esac
    done

    if [[ -n $ab ]]; then
        local ahead=${${ab%% *}#+} behind=${ab##*-}
        if   (( ahead && behind )); then char=$'⇅'
        elif (( ahead ));           then char=$'↱'
        elif (( behind ));          then char=$'↰'
        fi
    fi

    if [[ $head == '(detached)' ]]; then
        local tag
        tag=$(command git describe --exact-match --tags HEAD 2>/dev/null) \
        && head="◈ $tag" || head="➦ ${oid[1,7]}"
    else
        head="$char $head"
    fi

    if   [[ -e $gitdir/BISECT_LOG ]]; then mode=' <B>'
    elif [[ -e $gitdir/MERGE_HEAD ]]; then mode=' >M<'
    elif [[ -d $gitdir/rebase-merge || -d $gitdir/rebase-apply ]]; then mode=' >R>'
    fi

    local changes=$unstaged$staged
    git_ref="$head${changes:+ $changes}$mode"
}

_idax_precmd() {
    local line="" git_root git_ref

    if [[ $USERNAME != "$DEFAULT_USER" || -n $SSH_CLIENT ]]; then
        line+="%(!.%F{yellow}.%F{$IDAX_FG})%n%F{white}@%F{$IDAX_FG}${_idax_distro}%F{white} in%f "
    fi

    if [[ -n $VIRTUAL_ENV ]]; then
        _idax_esc "${VIRTUAL_ENV:t}"
        line+="%F{$IDAX_VENV_FG}($REPLY)%f "
    fi

    if _idax_git; then
        local rel=${${PWD#$git_root}#/}
        _idax_esc "${git_root/#$HOME/~}";  line+="%F{$IDAX_FG}$REPLY $IDAX_SEP%f "
        _idax_esc "$git_ref";              line+="%F{$IDAX_GIT_FG}$REPLY%f %F{$IDAX_FG}$IDAX_SEP%f"
        if [[ -n $rel ]]; then
        _idax_esc "$rel";                  line+=" %F{$IDAX_FG}$REPLY%f"
        fi
    else
        line+="%F{$IDAX_FG}%~%f"
    fi

    typeset -g _idax_line=$line
}

setopt prompt_subst
autoload -Uz add-zsh-hook
add-zsh-hook precmd _idax_precmd

PROMPT='%B%F{$IDAX_FG}╭─%f${_idax_line}
%b%F{$IDAX_FG}╰─λ%f '

RPROMPT='%B%(?..%F{red}✘)%(!.%F{yellow}⚡.)%(1j.%F{cyan}⚙.)%f%b'
