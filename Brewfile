# Brewfile — CLI tools and fonts, installed on macOS and Linux.
# macOS-only packages and apps are in Brewfile.macos.

tap "hashicorp/tap", trusted: true
tap "epk/epk", trusted: true

########## Shell / terminal ##########
brew "bash-completion@2"
brew "bat"
brew "btop"
brew "direnv"
brew "eza"
brew "fd"
brew "fzf"
brew "fzy"
brew "gnu-getopt"
brew "herdr"
brew "lynx"
brew "neovim"
brew "ranger"
brew "ripgrep"
brew "starship"
brew "tealdeer"
brew "tmux"
brew "tree"
brew "zoxide"
brew "zsh-completions"

########## Git / GitHub ##########
brew "act"
brew "actionlint"
brew "gh"
brew "git"
brew "git-filter-repo"
brew "git-lfs"
brew "gitui"
brew "lazygit"

########## Containers / Kubernetes / cloud ##########
brew "awscli"
brew "awscurl"
brew "colima"
brew "docker"
brew "docker-buildx"
brew "docker-compose"
brew "helm"
brew "k9s"
brew "kubectx"
brew "kubernetes-cli"
brew "opa"
brew "trivy"
brew "hashicorp/tap/terraform", trusted: true

########## Languages / build ##########
brew "autoconf"
brew "bun"
brew "go"
brew "just"
brew "lld"
brew "node"
brew "openjdk@17"
brew "pnpm"
brew "poetry"
brew "rust"
brew "uv"
brew "yamllint"

########## Data / databases ##########
brew "duckdb"
brew "jq"
brew "mongosh"
brew "sqlcmd"
brew "turso"
brew "yq"

########## AI ##########
brew "hf"
brew "models"
brew "ollama", restart_service: (OS.mac? ? :changed : false)
brew "opencode"
brew "pi-coding-agent"
brew "rtk"
cask "codex"

########## Network / transfer ##########
brew "aria2"
brew "curl"
brew "rclone"
brew "syncthing"
brew "tcptraceroute"
brew "wget"

########## Testing / security ##########
brew "aircrack-ng"
brew "clamav"                     # needs freshclam.conf/clamd.conf before `brew services start`
brew "diceware"
brew "gnupg"
brew "hashcat"
brew "k6"
brew "nikto"
brew "nmap"
brew "playwright-cli"
brew "sqlmap"

########## Media / disks / Android ##########
brew "adb-enhanced"
brew "ffmpeg"
brew "sevenzip"
brew "smartmontools"
brew "testdisk"

########## Libraries ##########
brew "aom"
brew "eigen"
brew "fribidi"
brew "numpy"
brew "openjpeg"
brew "snappy"

########## Fonts ##########
cask "font-jetbrains-mono-nerd-font"   # used by alacritty.toml
cask "font-jetbrains-mono"
cask "font-bigblue-terminal-nerd-font"
cask "font-cascadia-code"
cask "font-fira-code"
cask "font-fira-code-nerd-font"
cask "font-fira-mono-nerd-font"
cask "epk/epk/font-sf-mono-nerd-font", trusted: true
