# ~/.zprofile — login shell setup (runs once per login)

########## macOS ##########
if [[ "$OSTYPE" == darwin* ]]; then
  # Homebrew
  if [[ -x /opt/homebrew/bin/brew ]]; then          # Apple Silicon
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
  elif [[ -x /usr/local/bin/brew ]]; then           # Intel
    eval "$(/usr/local/bin/brew shellenv zsh)"
  fi

  # Some TUI apps expect this on macOS
  export XDG_RUNTIME_DIR="$HOME/Library/Caches/TemporaryItems"
fi

########## Linux (WSL / Ubuntu) ##########
if [[ -d /home/linuxbrew/.linuxbrew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"
fi

########## XDG ##########
export XDG_CONFIG_HOME="$HOME/.config"

########## PATH extras ##########
export PATH="$HOME/.local/bin:$PATH"
