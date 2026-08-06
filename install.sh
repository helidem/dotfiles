#!/usr/bin/env bash
#
# Bootstrap a fresh Linux system: zsh + oh-my-zsh + plugins + tmux + symlinks.
# Idempotent: safe to re-run anytime.
#
# Usage:
#   git clone <your-repo-url> ~/dotfiles && ~/dotfiles/install.sh

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

info()  { printf '\033[1;34m[*]\033[0m %s\n' "$*"; }
ok()    { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

# --- 1. Packages ---------------------------------------------------------

# Entries are "binary:package" — they differ for e.g. wl-clipboard (wl-copy).
install_packages() {
  local pkgs=(zsh:zsh git:git curl:curl tmux:tmux)

  # A clipboard helper lets tmux copy to the real clipboard. Only useful with a
  # graphical session — on a headless box tmux falls back to OSC 52.
  if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    pkgs+=(wl-copy:wl-clipboard)
  elif [ -n "${DISPLAY:-}" ]; then
    pkgs+=(xclip:xclip)
  fi

  local missing=() bin pkg
  for p in "${pkgs[@]}"; do
    bin="${p%%:*}"; pkg="${p##*:}"
    command -v "$bin" >/dev/null 2>&1 || missing+=("$pkg")
  done
  if [ ${#missing[@]} -eq 0 ]; then
    ok "Packages already installed: ${pkgs[*]%%:*}"
    return
  fi

  info "Installing: ${missing[*]}"
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update -qq && sudo apt-get install -y "${missing[@]}"
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y "${missing[@]}"
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm --needed "${missing[@]}"
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y "${missing[@]}"
  else
    warn "Unknown package manager — install manually: ${missing[*]}"
    exit 1
  fi
}

# --- 2. Oh My Zsh ---------------------------------------------------------

install_ohmyzsh() {
  if [ -d "$HOME/.oh-my-zsh" ]; then
    ok "oh-my-zsh already installed"
  else
    info "Installing oh-my-zsh"
    RUNZSH=no KEEP_ZSHRC=yes sh -c \
      "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi
}

# --- 3. Zsh plugins -------------------------------------------------------

clone_plugin() {
  local url="$1" dest="$ZSH_CUSTOM/plugins/$2"
  if [ -d "$dest" ]; then
    ok "Plugin already installed: $2"
  else
    info "Installing plugin: $2"
    git clone --depth 1 "$url" "$dest"
  fi
}

install_plugins() {
  clone_plugin https://github.com/zsh-users/zsh-autosuggestions zsh-autosuggestions
  clone_plugin https://github.com/zsh-users/zsh-syntax-highlighting zsh-syntax-highlighting
  # Add more plugins here, then add them to plugins=(...) in zsh/.zshrc
}

# --- 4. Symlink dotfiles --------------------------------------------------

link() {
  local src="$1" dest="$2"
  if [ -L "$dest" ] && [ "$(readlink -f "$dest")" = "$(readlink -f "$src")" ]; then
    ok "Already linked: $dest"
    return
  fi
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    warn "Backing up existing $dest -> $dest.pre-dotfiles"
    mv "$dest" "$dest.pre-dotfiles"
  fi
  ln -sfn "$src" "$dest"
  ok "Linked $dest -> $src"
}

link_dotfiles() {
  link "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
  link "$DOTFILES/tmux/.tmux.conf" "$HOME/.tmux.conf"
}

# --- 5. Default shell -----------------------------------------------------

set_default_shell() {
  local zsh_path
  zsh_path="$(command -v zsh)"
  if [ "$(getent passwd "$USER" | cut -d: -f7)" = "$zsh_path" ]; then
    ok "zsh is already the default shell"
  else
    info "Setting zsh as default shell (may prompt for password)"
    chsh -s "$zsh_path"
  fi
}

# --- Run ------------------------------------------------------------------

install_packages
install_ohmyzsh
install_plugins
link_dotfiles
set_default_shell

ok "Done. Start a new terminal or run: exec zsh"
