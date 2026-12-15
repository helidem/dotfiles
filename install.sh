#!/usr/bin/env bash
#
# Bootstrap a fresh Linux system: zsh + oh-my-zsh + plugins + tmux + zellij +
# JetBrainsMono Nerd Font + MATE Terminal profile + symlinks.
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
  local pkgs=(zsh:zsh git:git curl:curl tmux:tmux unzip:unzip fc-cache:fontconfig)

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

# --- 4. Zellij -----------------------------------------------------------

# Latest static (musl) build from GitHub releases, dropped into ~/.local/bin.
install_zellij() {
  if command -v zellij >/dev/null 2>&1 || [ -x "$HOME/.local/bin/zellij" ]; then
    ok "zellij already installed"
    return
  fi

  local arch
  case "$(uname -m)" in
    x86_64|amd64)  arch=x86_64 ;;
    aarch64|arm64) arch=aarch64 ;;
    *) warn "No zellij build for $(uname -m) — skipping"; return ;;
  esac

  info "Installing zellij ($arch)"
  mkdir -p "$HOME/.local/bin"
  curl -fsSL "https://github.com/zellij-org/zellij/releases/latest/download/zellij-${arch}-unknown-linux-musl.tar.gz" \
    | tar -xz -C "$HOME/.local/bin" zellij
  chmod +x "$HOME/.local/bin/zellij"
  ok "zellij installed to ~/.local/bin/zellij"
}

# --- 5. Nerd Font ---------------------------------------------------------

# JetBrainsMono Nerd Font, installed per-user in ~/.local/share/fonts.
# Select "JetBrainsMono Nerd Font" in your terminal emulator afterwards.
install_nerd_font() {
  local name=JetBrainsMono
  local dest="$HOME/.local/share/fonts/${name}NerdFont"
  if [ -d "$dest" ] && ls "$dest"/*.ttf >/dev/null 2>&1; then
    ok "${name} Nerd Font already installed"
    return
  fi

  info "Installing ${name} Nerd Font"
  local tmp
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/$name.zip" \
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$name.zip"
  mkdir -p "$dest"
  unzip -oq "$tmp/$name.zip" '*.ttf' -d "$dest"
  rm -rf "$tmp"
  command -v fc-cache >/dev/null 2>&1 && fc-cache -f "$dest" >/dev/null
  ok "${name} Nerd Font installed to $dest"
}

# --- 6. MATE Terminal profile -------------------------------------------

# Adds a "Zellij" profile (runs zellij, JetBrainsMono Nerd Font) and makes it
# the default. Only on desktops that have mate-terminal (e.g. Parrot OS).
MATE_PROFILE=zellij

configure_mate_terminal() {
  if ! command -v mate-terminal >/dev/null 2>&1; then
    ok "mate-terminal not found — skipping profile"
    return
  fi
  if ! command -v gsettings >/dev/null 2>&1 || [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    warn "No desktop session (gsettings/D-Bus) — re-run install.sh from a MATE session to add the terminal profile"
    return
  fi

  local zellij_bin
  zellij_bin="$(command -v zellij || echo "$HOME/.local/bin/zellij")"

  info "Configuring MATE Terminal profile: $MATE_PROFILE"
  local schema="org.mate.terminal.profile:/org/mate/terminal/profiles/$MATE_PROFILE/"
  gsettings set "$schema" visible-name 'Zellij'
  gsettings set "$schema" use-custom-command true
  gsettings set "$schema" custom-command "$zellij_bin"
  gsettings set "$schema" use-system-font false
  gsettings set "$schema" font 'JetBrainsMono Nerd Font 12'

  # Register the profile (keep existing ones) and make it the default.
  local list
  list="$(gsettings get org.mate.terminal.global profile-list)"
  if [[ "$list" != *"'$MATE_PROFILE'"* ]]; then
    case "$list" in
      *"[]") list="['$MATE_PROFILE']" ;;
      *)     list="${list%]}, '$MATE_PROFILE']" ;;
    esac
    gsettings set org.mate.terminal.global profile-list "$list"
  fi
  gsettings set org.mate.terminal.global default-profile "$MATE_PROFILE"
  ok "MATE Terminal default profile: Zellij (JetBrainsMono Nerd Font)"
}

# --- 7. Symlink dotfiles --------------------------------------------------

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
  mkdir -p "$(dirname "$dest")"
  ln -sfn "$src" "$dest"
  ok "Linked $dest -> $src"
}

link_dotfiles() {
  link "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
  link "$DOTFILES/tmux/.tmux.conf" "$HOME/.tmux.conf"
  link "$DOTFILES/zellij/config.kdl" "$HOME/.config/zellij/config.kdl"
  link_clipcopy
}

# zellij runs its copy_command with the PATH it was started with, which for a
# terminal-profile launch may not include ~/.local/bin — /usr/local/bin always
# is, so the helper goes there.
link_clipcopy() {
  local src="$DOTFILES/bin/clipcopy" dest=/usr/local/bin/clipcopy
  if [ "$(readlink -f "$dest" 2>/dev/null)" = "$(readlink -f "$src")" ]; then
    ok "Already linked: $dest"
    return
  fi
  info "Linking $dest (needs sudo)"
  sudo ln -sfn "$src" "$dest"
  ok "Linked $dest -> $src"
}

# --- 8. Default shell -----------------------------------------------------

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
install_zellij
install_nerd_font
configure_mate_terminal
link_dotfiles
set_default_shell

ok "Done. Start a new terminal or run: exec zsh"
