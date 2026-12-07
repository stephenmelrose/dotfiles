# ~/.bashrc — sourced by all interactive bash shells (and by ~/.bash_profile).

# ---------------------------------------------------------------------------
# Homebrew
# ---------------------------------------------------------------------------
# `brew shellenv` prepends to PATH (so brew tools beat the macOS ones) and
# also sets MANPATH, INFOPATH and HOMEBREW_PREFIX. The HOMEBREW_PREFIX guard
# keeps nested shells from prepending the same entries over and over.
if [ -z "${HOMEBREW_PREFIX}" ]; then
    for brewBin in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
        if [ -x "${brewBin}" ]; then
            eval "$("${brewBin}" shellenv)"
            break
        fi
    done
    unset brewBin
fi

# ---------------------------------------------------------------------------
# Environment
# ---------------------------------------------------------------------------
# macOS ships bash 3.2 and nags about it. Only silence the nag when we are
# actually on that old a bash, so the warning comes back if something regresses.
if [ "${BASH_VERSINFO[0]}" -lt 4 ]; then
    export BASH_SILENCE_DEPRECATION_WARNING=1
fi

export GPG_TTY=$(tty)
export CLICOLOR=1
export EDITOR="${EDITOR:-vim}"
export VISUAL="${VISUAL:-$EDITOR}"
export LESS="-FRX"

# NB: TERM is deliberately NOT set here. The terminal emulator, tmux and ssh
# each negotiate their own value, and overriding it breaks key handling.

# Interactive-only below this point.
case $- in
    *i*) ;;
      *) return ;;
esac

# ---------------------------------------------------------------------------
# History
# ---------------------------------------------------------------------------
export HISTSIZE=""         # unlimited in memory
export HISTFILESIZE=""     # unlimited on disk
export HISTCONTROL=ignoreboth
export HISTTIMEFORMAT='%F %T  '
export HISTIGNORE='ls:ll:cd:pwd:exit:clear:gits'

# ---------------------------------------------------------------------------
# Shell options
# ---------------------------------------------------------------------------
# histappend matters most: without it every shell *overwrites* ~/.bash_history
# on exit, so concurrent terminals silently lose each other's history.
shopt -s checkwinsize histappend cmdhist cdspell no_empty_cmd_completion 2>/dev/null

if [ "${BASH_VERSINFO[0]}" -ge 4 ]; then
    shopt -s globstar dirspell checkjobs 2>/dev/null
fi

# Flush each command to the history file as it runs, rather than at exit.
case "${PROMPT_COMMAND}" in
    *history\ -a*) ;;
    *) PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; ${PROMPT_COMMAND}}" ;;
esac

# ---------------------------------------------------------------------------
# Completion
# ---------------------------------------------------------------------------
# bash-completion@2 needs bash >= 4.2, so Apple's bash 3.2 skips it.
if [ "${BASH_VERSINFO[0]}" -ge 4 ] && [ -r "${HOMEBREW_PREFIX}/etc/profile.d/bash_completion.sh" ]; then
    source "${HOMEBREW_PREFIX}/etc/profile.d/bash_completion.sh"
elif [ -r /etc/bash_completion ]; then
    source /etc/bash_completion
fi

# git ships its own completion, and bash-completion does not bundle one. When
# git comes from the Xcode command line tools rather than Homebrew, nothing
# else knows where to find it, so load it explicitly.
for completionFile in \
    "${HOMEBREW_PREFIX}/etc/bash_completion.d/git-completion.bash" \
    /Library/Developer/CommandLineTools/usr/share/git-core/git-completion.bash \
    /Applications/Xcode.app/Contents/Developer/usr/share/git-core/git-completion.bash \
    /usr/share/bash-completion/completions/git
do
    if [ -r "${completionFile}" ]; then
        source "${completionFile}"
        break
    fi
done
unset completionFile

# ---------------------------------------------------------------------------
# Aliases
# ---------------------------------------------------------------------------
alias grep='grep --color=auto'
alias ll='ls -lAh'
alias ..='cd ..'
alias ...='cd ../..'

alias dc='docker compose'
alias gits='git status'
alias gitd='git diff'
alias gitl='git log --oneline --graph --decorate -20'
alias k='kubectl'

# mkdir and cd into it
function mkcd {
    mkdir -p "${1}" && cd "${1}"
}

# ---------------------------------------------------------------------------
# Prompt colours
# ---------------------------------------------------------------------------
# 256-colour reference: http://misc.flogisoft.com/bash/tip_colors_and_formatting

reset=0
bold=1

# Generate a chained colour
function clr {
    local clr="${reset}"
    for param in "$@"
    do
        local clr="${clr};${param}"
    done
    echo "\[\e[${clr}m\]"
}

# Generate text colour
function tclr {
    if [ "${1}" != "" ]; then
        echo "38;5;${1}"
    fi
}

# Generate background colour
function bclr {
    if [ "${1}" != "" ]; then
        echo "48;5;${1}"
    fi
}

# Set defaults
host="$(clr ${bold} $(tclr 75))" # Blue
path="$(clr ${bold} $(tclr 254))" # White

# ---------------------------------------------------------------------------
# Git prompt
# ---------------------------------------------------------------------------
# Prefer git's own __git_ps1: it reads .git directly instead of shelling out to
# `git branch | grep | sed` on every prompt, and it knows about dirty state,
# stashes, upstream divergence and in-progress rebases/merges.
GIT_PS1_SHOWDIRTYSTATE=1
GIT_PS1_SHOWSTASHSTATE=1
GIT_PS1_SHOWUPSTREAM=auto
# GIT_PS1_SHOWUNTRACKEDFILES=1   # off: expensive in large repos

for gitPromptFile in \
    "${HOMEBREW_PREFIX}/etc/bash_completion.d/git-prompt.sh" \
    /Library/Developer/CommandLineTools/usr/share/git-core/git-prompt.sh \
    /Applications/Xcode.app/Contents/Developer/usr/share/git-core/git-prompt.sh \
    /usr/share/git-core/contrib/completion/git-prompt.sh
do
    if [ -r "${gitPromptFile}" ]; then
        source "${gitPromptFile}"
        break
    fi
done
unset gitPromptFile

if [ "$(type -t __git_ps1)" = "function" ]; then
    function gitPrompt {
        __git_ps1 " (%s)"
    }
else
    # Fallback: one process instead of three (needs git >= 2.22).
    function gitPrompt {
        local branch
        branch="$(git branch --show-current 2>/dev/null)"
        if [ -n "${branch}" ]; then
            echo " (${branch})"
        fi
    }
fi

# ---------------------------------------------------------------------------
# AWS profile
# ---------------------------------------------------------------------------
# Show the active AWS_PROFILE in the prompt, so it is obvious which account a
# command is about to hit.
function awsProfile {
    if [ -n "${AWS_PROFILE}" ]; then
        echo " [${AWS_PROFILE}]"
    fi
}

# PS1
#   user  cwd  (git branch)  [aws profile]  $
export PS1="${host}\u${path} \w\[\e[1;0;33m\]\$(gitPrompt)\[\e[1;0;91m\]\$(awsProfile)$(clr) \$ "

# ---------------------------------------------------------------------------
# Local settings (not in version control)
# ---------------------------------------------------------------------------
if [ -f ~/.localrc ]; then
    source ~/.localrc
fi

# ---------------------------------------------------------------------------
# Tidy up PATH last — removes duplicates left by nested shells and ~/.localrc,
# keeping the first occurrence of each entry.
# ---------------------------------------------------------------------------
function dedupePath {
    local IFS=:
    local dir
    local newPath=
    for dir in ${PATH}; do
        case ":${newPath}:" in
            *":${dir}:"*) ;;
            *) newPath="${newPath:+${newPath}:}${dir}" ;;
        esac
    done
    export PATH="${newPath}"
}
dedupePath
