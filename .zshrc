###############################################################################
# zshrc — merged from Mischa's dotfiles (prompt/history style) and my own
# old-machine config (zinit plugins, docker/aws/gh aliases, helper functions).
#
# Secrets and machine-specific stuff live in ~/.privaterc (chmod 600).
###############################################################################

########## Platform ##########
#
if [[ "$OSTYPE" == darwin* ]]; then
  _ls_color='-G'                # BSD ls
  _clip='pbcopy'
  _open='open'
  export PNPM_HOME="$HOME/Library/pnpm"
else
  _ls_color='--color=auto'      # GNU ls
  [[ -n "$WAYLAND_DISPLAY" ]] && _clip='wl-copy' || _clip='xclip -selection clipboard'
  _open='xdg-open'
  export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"

  # Linux terminals usually start non-login shells, which skip .zprofile
  if [[ -z "$HOMEBREW_PREFIX" && -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"
  fi
fi

########## Environment ##########
#
if [[ -n "$DOTFILES_VI_MODE" ]]; then
  set -o vi                     # opt-in: DOTFILES_VI_MODE=1 in .privaterc
else
  bindkey -e                    # emacs mode (old-machine muscle memory)
fi

export VISUAL=nvim
export EDITOR=nvim
export PAGER=less
export LESS="-R"
export BROWSER=firefox

# Directories
export REPOS="$HOME/Repos"
export GITUSER="avinashadrv"
export GHREPOS="$REPOS/github.com/$GITUSER"
export DOTFILES="${${(%):-%x}:A:h}"   # wherever this file really lives
export SCRIPTS="$DOTFILES/bin"

########## Path Configurations ##########
#
setopt extended_glob null_glob

path=(
  $path
  $HOME/bin
  $HOME/.local/bin
  $HOME/go/bin
  $SCRIPTS
  $HOME/.antigravity/antigravity/bin          # Antigravity
  $HOME/.opencode/bin                         # opencode
  /opt/homebrew/opt/openjdk@21/bin            # Java 21, if installed
)

typeset -U path             # no duplicates
path=($^path(N-/))          # drop entries that don't exist
export PATH

[[ -d "$PNPM_HOME" ]] && export PATH="$PNPM_HOME:$PATH"

# Colima docker socket, only if colima has been started at least once
[[ -S "$HOME/.colima/default/docker.sock" ]] &&
  export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"

########## History ##########
#
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000

setopt append_history
setopt share_history
setopt hist_ignore_space        # don't save lines starting with a space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_find_no_dups
setopt hist_reduce_blanks
unsetopt extended_history       # keep the plain `cmd` format

# Noise we never want to recall
HISTORY_IGNORE="(cd|cd *|ls|ls *|ll|ll *|pwd|clear|c|exit|e|\
docker ps|docker ps *|docker logs|docker logs *|dp|dp *|dpa|dpa *|di|di *|\
d|d *|export|export *|eval|eval *|cat|cat *|echo|echo *)"

########## Plugins (zinit) ##########
#
ZINIT_HOME="$HOME/.local/share/zinit/zinit.git"

if [[ -f "$ZINIT_HOME/zinit.zsh" ]]; then
  source "$ZINIT_HOME/zinit.zsh"

  zinit light zsh-users/zsh-syntax-highlighting
  zinit light zsh-users/zsh-completions
  zinit light zsh-users/zsh-autosuggestions
  zinit light Aloxaf/fzf-tab

  # oh-my-zsh snippets (no framework, just the useful bits)
  zinit snippet OMZP::git
  zinit snippet OMZP::sudo
  zinit snippet OMZP::alias-finder
  zinit snippet OMZP::aws
  zinit snippet OMZP::kubectl
  zinit snippet OMZP::kubectx
  zinit snippet OMZP::command-not-found
  zinit snippet OMZP::ssh-agent

  # completions must be loaded before cdreplay
  autoload -Uz compinit && compinit -u
  zinit cdreplay -q
else
  echo "zinit not found at $ZINIT_HOME — run $DOTFILES/install.sh" >&2
  autoload -Uz compinit && compinit -u
fi

########## Completion ##########
#
fpath+=~/.zfunc

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
[[ -n "$LS_COLORS" ]] && zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':completion:*' group-name ''

# fzf-tab previews (eza if installed)
if command -v eza >/dev/null; then
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
  zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --color=always $realpath'
else
  zstyle ':fzf-tab:complete:cd:*' fzf-preview "ls -1 $_ls_color \$realpath 2>/dev/null"
  zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview "ls -1 $_ls_color \$realpath 2>/dev/null"
fi

# Install more completions like this:
#   talosctl completion zsh > ~/.zfunc/_talosctl

########## Keybindings ##########
#
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey '^[w' kill-region
bindkey ' ' magic-space           # expand !history while typing

# edit the current command line in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^x^e' edit-command-line

# copy the current command line to the clipboard
copy-command() {
  print -rn -- "$BUFFER" | ${=_clip}
  zle -M "Copied to clipboard"
}
zle -N copy-command
bindkey '^xc' copy-command

# clear the screen but keep what you were typing
clear-keep-buffer() { zle clear-screen }
zle -N clear-keep-buffer
bindkey '^X0' clear-keep-buffer

########## Prompt (starship) ##########
#
# ~/.config/starship.toml is stowed from this repo
command -v starship >/dev/null && eval "$(starship init zsh)"

########## Shell integrations ##########
#
command -v fzf >/dev/null && eval "$(fzf --zsh)"

# `cd` itself becomes zoxide-aware (old-machine behaviour).
# Swap for `zoxide init zsh` if you'd rather keep plain cd.
command -v zoxide >/dev/null && eval "$(zoxide init --cmd cd zsh)"

command -v direnv >/dev/null && eval "$(direnv hook zsh)"

########## Aliases ##########
#
# core
alias v=nvim
alias vim=nvim
alias c='clear'
alias e='exit'
alias t='tmux'
alias clip="$_clip"

# ls
alias ls="ls $_ls_color"
alias ll='ls -alh'
alias l='ls -lh'
alias la='ls -alh'

# navigation
alias dot='cd $DOTFILES'
alias repos='cd $REPOS'
alias ghrepos='cd $GHREPOS'
alias gr='ghrepos'
alias scripts='cd $SCRIPTS'

# docker / compose
alias d='docker'
alias dp='docker ps'
alias dpa='docker ps -a'
alias di='docker images'
alias dc='docker compose'
alias dce='docker compose exec'
alias dcb='docker compose build'
alias dcr='docker compose run'
alias dcd='docker compose down'

# aws
alias aws-dev-login='aws sso login --profile dev'
alias aws-prod-login='aws sso login --profile prod'

# github
alias ghc='gh copilot suggest'
alias ghclone='gh repo clone'
alias gho='gh repo create'

# git
alias gs='git status'
alias gp='git pull'
alias lg='lazygit'

# terraform (if installed)
alias tf='terraform'
alias tp='terraform plan'

# kubernetes
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgpa='kubectl get pods -A'
alias kgs='kubectl get svc'
alias ktx='kubectx'
alias kns='kubens'
# homelab contexts (old machine)
# alias kcs='kubectl config use-context admin@homelab-staging'
# alias kcp='kubectl config use-context admin@homelab-production'

# fzf helpers
alias fp="fzf --preview 'bat --style=numbers --color=always --line-range :500 {}'"
alias vf='nvim $(fp)'
alias bm='bat -l=md --style=plain --paging=always'

# AI CLIs
alias ccd='claude --dangerously-skip-permissions'
alias cy='codex --yolo'
alias hd='herdr'

# misc
alias lastmod='find . -type f -not -path "*/\.*" -exec ls -lrt {} +'
alias list-models='fetch_litellm_models | jq .'

# suffix aliases: `README.md` opens in bat, `shot.png` opens in the default app
alias -s md='bat'
alias -s json='bat'
alias -s yaml='bat'
alias -s png="$_open"
alias -s jpg="$_open"
alias -s gif="$_open"
alias -s mp4="$_open"
alias -s mov="$_open"
alias -s pdf="$_open"
alias -s go='$EDITOR'
alias -s js='$EDITOR'
alias -s ts='$EDITOR'

########## Functions ##########
#
# Homebrew's buildx is a standalone binary, not a docker plugin
docker() {
  if [[ "$1" == "buildx" ]] && (( $+commands[docker-buildx] )); then
    command docker-buildx "${@:2}"
  else
    command docker "$@"
  fi
}

# encrypt/decrypt with a key file (path set in ~/.privaterc)
export ENCRYPT_KEY_FILE="${ENCRYPT_KEY_FILE:-$HOME/Documents/sshkeys/enc.key}"

encrypt() {
  [[ -z "$1" ]] && echo "Usage: encrypt <filename>" && return 1
  [[ ! -f "$1" ]] && echo "Error: File not found" && return 1
  [[ ! -f "$ENCRYPT_KEY_FILE" ]] && echo "Error: Key file not found: $ENCRYPT_KEY_FILE" && return 1

  openssl enc -aes-256-cbc -salt -pbkdf2 -iter 100000 \
    -in "$1" -out "$1.enc" -pass file:"$ENCRYPT_KEY_FILE" &&
    echo "✓ Encrypted: $1.enc"
}

decrypt() {
  [[ -z "$1" ]] && echo "Usage: decrypt <filename.enc>" && return 1
  [[ ! -f "$1" ]] && echo "Error: File not found" && return 1
  [[ "$1" != *.enc ]] && echo "Error: Input file must end with .enc" && return 1
  [[ ! -f "$ENCRYPT_KEY_FILE" ]] && echo "Error: Key file not found: $ENCRYPT_KEY_FILE" && return 1

  openssl enc -aes-256-cbc -d -pbkdf2 -iter 100000 \
    -in "$1" -out "${1%.enc}" -pass file:"$ENCRYPT_KEY_FILE" &&
    echo "✓ Decrypted: ${1%.enc}"
}

########## Private config (never committed) ##########
#
# Tokens, AWS profiles, gateway/proxy helpers, and anything host-specific.
if [[ -f "$HOME/.privaterc" ]]; then
  source "$HOME/.privaterc"
else
  echo "hint: create ~/.privaterc (chmod 600) for tokens/secrets" >&2
fi
export PATH="$HOME/.local/bin:$PATH"
