# Dotfiles

My shell, terminal and editor setup for macOS and Linux, plus one script that
installs everything.

## Install

```bash
git clone https://github.com/avinashadev/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

| Command                     | What it does                                       |
| --------------------------- | -------------------------------------------------- |
| `./install.sh`              | Link configs, install every package and app        |
| `./install.sh --no-apps`    | Same, without GUI apps                             |
| `./install.sh --links-only` | Only link configs, zinit and `~/.privaterc`        |
| `./install.sh --dry-run`    | Show what would happen, change nothing             |

It is safe to re-run. Any real file in the way is moved to
`~/.dotfiles-backup/<timestamp>/`. If one package fails, the rest still install
and the failures are listed at the end.

**macOS:** sign in to the App Store first, or Xcode and Numbers will fail.

**Linux:** works on apt, dnf and pacman systems. Homebrew provides the CLI tools,
so versions match the Mac. Desktop apps come from Flatpak where a Linux version
exists (KeePassXC replaces MacPass), and are skipped on WSL and servers.

Ubuntu 24.04 packages Alacritty 0.13, which ignores the `[terminal.shell]` block, so
it opens plain zsh instead of tmux. Version 0.15 or newer works fully.

## What's here

| Path                             | Purpose                                     |
| -------------------------------- | ------------------------------------------- |
| `.zshrc`, `.zprofile`            | zsh: zinit plugins, aliases, functions      |
| `.tmux.conf`, `.inputrc`         | tmux and readline                           |
| `.config/`                       | alacritty, btop, git, herdr, nvim (LazyVim), rex, starship, zed |
| `Brewfile`                       | CLI tools and fonts, both platforms         |
| `Brewfile.macos`                 | macOS-only packages, apps, App Store        |
| `privaterc.example`              | Template for `~/.privaterc`                 |

Configs are symlinked, so editing them in `$HOME` edits this repo. To track a new
one, add it at the same path as in `$HOME` and list it in `LINKS` in `install.sh`.

Not used by `install.sh`, kept from the original fork: `.bashrc`,
`.bash_profile`, `fonts/`, `k9s/`, `newsboat/`, `scripts/`, `skhdrc`, `sway/`,
`vim/`, `wezterm.lua`, `windows/`.

## Secrets

This repo is public. Tokens go in `~/.privaterc`, which `.zshrc` loads and git
never sees.

## Credits

Forked from [mischavandenburg/dotfiles](https://github.com/mischavandenburg/dotfiles).
