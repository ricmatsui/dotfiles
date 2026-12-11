# ~/.zshrc
#
# source ~/synced/Projects/dotfiles/zshrc

autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats '[%b] '
zstyle ':vcs_info:git+set-message:*' hooks bare-dot
+vi-bare-dot() { [[ $(git rev-parse --is-bare-repository 2>/dev/null) == true ]] && hook_com[branch]=.; return 0 }

unsetopt correct_all
unsetopt correct

ulimit -n 2048

# Setup Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

# Override to use GPGTools
export PATH="/usr/local/MacGPG2/bin:$PATH"

# Set up bin
export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:$HOME/.cargo/bin"
export PATH="$PATH:$HOME/go/bin"
export PATH="$PATH:$HOME/synced/Projects/scripts"
export PATH="$HOMEBREW_PREFIX/opt/ffmpeg-full/bin:$PATH"

# Init GPG Agent passphrase prompt
export GPG_TTY=$(tty)

# Load z command
source "$HOMEBREW_PREFIX/etc/profile.d/z.sh"

# Init asdf
export PATH="$HOME/.asdf/shims:$PATH"

# Init fnm
eval "$(fnm env)"

# Init mise
eval "$(mise activate zsh)"

export PNPM_HOME="$HOME/Library/pnpm"
export PATH="$HOME/Library/pnpm:$PATH"
export PATH="$HOME/Library/pnpm/bin:$PATH"

# Init rbenv
eval "$(rbenv init -)"

# Set pipenv venv
export PIPENV_VENV_IN_PROJECT=1

# Configure Android SDK
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/tools
export PATH=$PATH:$ANDROID_HOME/tools/bin
export PATH=$PATH:$ANDROID_HOME/platform-tools

# Configure Java
export JAVA_HOME=$(/usr/libexec/java_home)

# Init direnv
eval "$(direnv hook zsh)"

# Prompt - directory, exit code, privileges
setopt PROMPT_SUBST
export PROMPT='%(?..%?! )${vcs_info_msg_0_}%1d %# '

# Enable ls colors
export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced

# Disable cycling through suggestions
setopt NO_AUTO_MENU

# Do not add commands starting with space to history
setopt HIST_IGNORE_SPACE

# Auto correct commands
setopt CORRECT
setopt CORRECT_ALL

# Shortcuts

alias cl="claude"
alias claude-personal="CLAUDE_CONFIG_DIR=~/.claude-personal claude"
alias clp="claude-personal"
alias clm="CLAUDE_CONFIG_DIR=~/.claude claude-memories"
alias clpm="CLAUDE_CONFIG_DIR=~/.claude-personal claude-memories"

# Name a new session before its first prompt. `/rename <name>` runs locally (no
# model turn) and is the only path that writes the name to both the session
# registry, which /list-agents reads, and the transcript, which the /resume
# picker reads -- a SessionStart hook reaches neither. Invocations carrying
# their own arguments (a prompt, --resume, -p) pass through untouched and fall
# back to the UserPromptSubmit hook in claude.json.
claude() {
  if (( $# == 0 )); then
    local name
    name=$(~/synced/Projects/dotfiles/claude-session-name.sh) || name=""
    if [[ -n $name ]]; then
      command claude "/rename $name"
      return
    fi
  fi
  command claude "$@"
}

# cd into Claude's auto-memory for this project, under $CLAUDE_CONFIG_DIR.
# Claude keys project dirs by the git root (cwd outside a repo) with
# non-alphanumerics as dashes.
claude-memories() {
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
  cd ${CLAUDE_CONFIG_DIR:-~/.claude}/projects/${root//[^a-zA-Z0-9]/-}/memory
}

# Docker
alias dc='docker compose'
alias dce='docker compose exec'

# Git
alias g='git'
alias ga='git add'
alias gb='git branch'
alias gbnm='git branch --no-merged'
alias gc='git commit'
alias gcnv='git commit --no-verify -m WIPNV'
alias gca='git commit -a'
alias gcp='git cherry-pick'
alias gco='git checkout'
alias gcob='git checkout -b'
alias gd='git diff'
alias gds='git diff --cached'
alias gf='git fetch'
alias gg='git log --graph --date-order --oneline --decorate --all'
#alias gh='git hack'
alias gl='git log'
alias gp='git push'
alias gpo='git push --set-upstream origin'
alias gpoh='git push --set-upstream origin HEAD'
alias gP='git pull'
alias gr='git rebase -i'
alias grhrd='git reset --hard'
alias gs='git status'
alias gst='git stash'
alias gstp='git stash pop'

# ls
alias lsa='ls -ahl'

# Vim
alias fswp='find . -name "*.swp" -o -name "*.swo"'

# Rake
alias r='rake'

# Other
alias es='ec2-ssh ec2-user'
alias dockerenter='docker run -it --privileged --pid=host debian nsenter -t 1 -m -u -n -i sh'
alias wiresharkstart="docker run --rm -ti --net=host --privileged -v $HOME:/root:ro -e XAUTHORITY=/root/.Xauthority -e DISPLAY='192.168.1.119:0' manell/wireshark"

export EDITOR='nvim'

alias vim='nvim'
alias vi='nvim'

# Enable mouse scrolling for less, prevent clearing screen
export LESS="-R -X"

alias icat="kitty +kitten icat"

# Use the kitty ssh kitten, except for hosts with `Tag kitten-bypass` in ssh_config
function ssh() {
    if command ssh -G "$@" 2>/dev/null | grep -qx 'tag kitten-bypass'; then
        TERM=xterm-256color command ssh "$@"
    else
        kitty +kitten ssh "$@"
    fi
}

# Display $1 in terminal title.
function set-term-title() {
    if [[ -t 1 ]]; then
        print -rn -- $'\e]0;'${(V)1}$'\a'
    elif [[ -w $TTY ]]; then
        print -rn -- $'\e]0;'${(V)1}$'\a' >$TTY
    fi
}

# When a command is running, display it in the terminal title.
function set-term-title-preexec() {
    set-term-title $1${(V%):-" > %1d"}
}

# When no command is running, display the current directory in the terminal title.
function set-term-title-precmd() {
    set-term-title ${(V%):-"%1d"}
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec set-term-title-preexec
add-zsh-hook precmd set-term-title-precmd

# Set up completions
autoload -Uz compinit
compinit
