#!/usr/bin/env bash
# install.sh — set up this machine (macOS or Linux) from this repo.
#
#   ./install.sh               link configs, install every package and app
#   ./install.sh --no-apps     same, without GUI apps
#   ./install.sh --links-only  only link configs, zinit and ~/.privaterc
#   ./install.sh --dry-run     show what would happen, change nothing
#
# Safe to re-run. Files it would replace are moved to ~/.dotfiles-backup/.
# Linux: apt, dnf and pacman systems, with Homebrew for the CLI tools.
#
# Must stay compatible with bash 3.2, which is what macOS ships.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
ZINIT_HOME="$HOME/.local/share/zinit/zinit.git"

ALACRITTY_VERSION=0.17.0
ALACRITTY_SHA256=ad8d7de35fb38e43184776cac6dfee05ca325caa0b6639a06a55e54e4b026620

# Paths relative to both the repo and $HOME
LINKS=(
  .zshrc
  .zprofile
  .tmux.conf
  .inputrc
  .config/starship.toml
  .config/alacritty/alacritty.toml
  .config/btop/btop.conf
  .config/git/ignore
  .config/herdr/config.toml
  .config/nvim
  .config/zed/settings.json
)
LINKS_MACOS=(
  .config/rex/init.lua
)

# Linux counterparts of the apps in Brewfile.macos (KeePassXC for MacPass)
FLATPAKS=(
  com.google.Chrome
  com.vivaldi.Vivaldi
  org.blender.Blender
  org.keepassxc.KeePassXC
  org.localsend.localsend_app
  org.mozilla.firefox
  org.speedcrunch.SpeedCrunch
  org.videolan.VLC
)

DRY_RUN=0
LINKS_ONLY=0
APPS=1
FAILED=""

########## helpers ##########

step() { printf '\n==> %s\n' "$*"; }
die()  { echo "error: $*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# run <cmd...> — execute, or just print it in a dry run
run() {
  if ((DRY_RUN)); then
    echo "would run: $*"
  else
    "$@"
  fi
}

# try <label> <cmd...> — keep going when one part fails, report it at the end
try() {
  local label="$1"
  shift
  if ! run "$@"; then
    echo "FAILED: $label" >&2
    FAILED="$FAILED
  - $label"
  fi
}

# run_remote <shell> <url> — download fully before executing
run_remote() {
  local script rc=0
  script="$(mktemp)"
  curl -fsSL "$2" -o "$script" && "$1" "$script" || rc=$?
  rm -f "$script"
  return "$rc"
}

########## configs ##########

link() {
  local source="$DOTFILES/$1" target="$HOME/$1"

  if [[ "$target" -ef "$source" ]]; then
    echo "ok       ~/$1"
    return
  fi
  if ((DRY_RUN)); then
    if [[ -e "$target" && ! -L "$target" ]]; then
      echo "would back up and link ~/$1"
    else
      echo "would link ~/$1"
    fi
    return
  fi
  if [[ -L "$target" ]]; then
    echo "relink   ~/$1 (was -> $(readlink "$target"))"
    rm "$target"
  elif [[ -e "$target" ]]; then
    echo "backup   ~/$1 -> $BACKUP/$1"
    mkdir -p "$(dirname "$BACKUP/$1")"
    mv "$target" "$BACKUP/$1"
  fi
  mkdir -p "$(dirname "$target")"
  ln -s "$source" "$target"
  echo "linked   ~/$1"
}

setup_configs() {
  local path
  step "Linking configs"
  for path in "${LINKS[@]}"; do link "$path"; done
  if [[ "$OS" == Darwin ]]; then
    for path in "${LINKS_MACOS[@]}"; do link "$path"; done
  fi

  if [[ ! -f "$HOME/.privaterc" ]]; then
    run install -m 600 "$DOTFILES/privaterc.example" "$HOME/.privaterc"
    ((DRY_RUN)) || echo "created  ~/.privaterc — add your tokens there"
  fi
  run mkdir -p "$HOME/.zfunc"

  if [[ ! -f "$ZINIT_HOME/zinit.zsh" ]]; then
    try "zinit" git clone --depth 1 https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
  fi
}

########## packages ##########

linux_packages() {
  step "Installing system packages"
  if have apt-get; then
    run sudo apt-get update
    run sudo apt-get install -y build-essential procps curl file git zsh unzip \
      fontconfig xclip wl-clipboard xdg-utils
  elif have dnf; then
    run sudo dnf install -y gcc gcc-c++ make procps-ng curl file git zsh unzip \
      fontconfig xclip wl-clipboard xdg-utils
  elif have pacman; then
    run sudo pacman -Syu --needed --noconfirm base-devel procps-ng curl file git zsh unzip \
      fontconfig xclip wl-clipboard xdg-utils
  else
    die "no supported package manager found (apt, dnf or pacman)"
  fi
}

load_brew() {
  local brew
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    if [[ -x "$brew" ]]; then
      eval "$("$brew" shellenv bash)"
      return 0
    fi
  done
  return 1
}

setup_brew() {
  step "Homebrew"
  if load_brew; then
    echo "ok       $(command -v brew)"
    return
  fi
  if ((DRY_RUN)); then
    echo "would install Homebrew"
    return
  fi
  sudo -v
  NONINTERACTIVE=1 run_remote bash https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
  load_brew || die "Homebrew installed but brew was not found"
}

setup_claude_code() {
  step "Claude Code"
  if have claude || [[ -x "$HOME/.local/bin/claude" ]]; then
    echo "ok       claude"
  else
    try "Claude Code" run_remote bash https://claude.ai/install.sh
  fi
}

########## apps ##########

install_alacritty_dmg() {
  local tmp rc=0
  tmp="$(mktemp -d)"
  {
    curl -fsSL -o "$tmp/alacritty.dmg" \
      "https://github.com/alacritty/alacritty/releases/download/v$ALACRITTY_VERSION/Alacritty-v$ALACRITTY_VERSION.dmg" &&
      echo "$ALACRITTY_SHA256  $tmp/alacritty.dmg" | shasum -a 256 -c - &&
      hdiutil attach -quiet -nobrowse -readonly -mountpoint "$tmp/mnt" "$tmp/alacritty.dmg" &&
      cp -R "$tmp/mnt/Alacritty.app" /Applications/
  } || rc=$?
  if [[ -d "$tmp/mnt/Alacritty.app" ]]; then
    hdiutil detach -quiet "$tmp/mnt" || true
  fi
  rm -f "$tmp/alacritty.dmg"
  return "$rc"
}

macos_apps() {
  step "Installing macOS packages and apps"
  try "Brewfile.macos" brew bundle install --no-upgrade --file="$DOTFILES/Brewfile.macos"
  if [[ -d /Applications/Alacritty.app ]]; then
    echo "ok       Alacritty"
  else
    try "Alacritty" install_alacritty_dmg
  fi
}

linux_apps() {
  local app
  step "Installing desktop apps"
  if grep -qi microsoft /proc/version || [[ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    echo "skipped  no Linux desktop session (WSL, SSH or a server)"
    return
  fi

  if have apt-get; then
    try "alacritty, flatpak" sudo apt-get install -y alacritty flatpak
  elif have dnf; then
    try "alacritty, flatpak" sudo dnf install -y alacritty flatpak
  else
    try "alacritty, flatpak" sudo pacman -S --needed --noconfirm alacritty flatpak
  fi

  try "Flathub" flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  # One at a time: not every app is published for every CPU architecture
  for app in "${FLATPAKS[@]}"; do
    try "flatpak $app" flatpak install --user -y --noninteractive flathub "$app"
  done

  # The Flatpak build would not read ~/.config/zed
  if ! have zed && [[ ! -x "$HOME/.local/bin/zed" ]]; then
    try "Zed" run_remote sh https://zed.dev/install.sh
  fi
}

########## login shell ##########

linux_login_shell() {
  local user zsh
  step "Login shell"
  user="$(id -un)"
  if [[ "$(getent passwd "$user" | cut -d: -f7)" == */zsh ]]; then
    echo "ok       zsh"
    return
  fi
  # The distro's zsh, since Homebrew's is not listed in /etc/shells
  zsh="$(grep -m1 '/zsh$' /etc/shells || true)"
  try "login shell" sudo usermod --shell "${zsh:-/bin/zsh}" "$user"
}

########## main ##########

for arg in "$@"; do
  case "$arg" in
    --dry-run)    DRY_RUN=1 ;;
    --links-only) LINKS_ONLY=1 ;;
    --no-apps)    APPS=0 ;;
    -h|--help)    sed -n '2,11s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; exit 0 ;;
    *)            die "unknown option: $arg (try --help)" ;;
  esac
done

OS="$(uname -s)"
[[ "$OS" == Darwin || "$OS" == Linux ]] || die "unsupported system: $OS"
[[ "$(id -u)" -ne 0 ]] || die "run as your normal user, not root (Homebrew refuses root)"
((DRY_RUN)) && echo "Dry run — nothing will be changed."

if ((LINKS_ONLY)); then
  setup_configs
else
  [[ "$OS" == Linux ]] && linux_packages
  setup_brew
  setup_configs

  step "Installing CLI tools and fonts"
  try "Brewfile" brew bundle install --no-upgrade --file="$DOTFILES/Brewfile"
  if [[ "$OS" == Linux ]]; then
    try "font cache" fc-cache -f
  fi
  setup_claude_code

  if ((APPS)); then
    if [[ "$OS" == Darwin ]]; then macos_apps; else linux_apps; fi
  fi
  [[ "$OS" == Linux ]] && linux_login_shell
fi

echo
if [[ -n "$FAILED" ]]; then
  echo "Finished, but these failed (details above):$FAILED"
  echo "Re-run ./install.sh to retry them."
  exit 1
fi
if ((DRY_RUN)); then
  echo "Dry run complete."
else
  echo "Done. Open a new terminal, or run: exec zsh -l"
fi
