# ~/.zshrc — managed by ~/dotfiles

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

# Custom plugins live in $ZSH_CUSTOM/plugins/ (installed by dotfiles/install.sh)
plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting  # must stay last
)

source "$ZSH/oh-my-zsh.sh"

# --- User configuration ---

export PATH="$PATH:$HOME/.local/bin"

# Aliases
command -v exegol >/dev/null 2>&1 || [ -x "$HOME/.local/bin/exegol" ] && \
  alias exegol="sudo -E $HOME/.local/bin/exegol"

# Functions

# Install BloodHound CE via bloodhound-cli (needs Docker). The CLI is kept in
# ~/bloodhound so it can be reused later (bloodhound-cli up / down / resetpwd).
install_bh() {
  local dir="$HOME/bloodhound"
  mkdir -p "$dir" && cd "$dir" || return 1
  sudo service docker start || return 1
  wget -q --show-progress -O bloodhound-cli-linux-amd64.tar.gz \
    https://github.com/SpecterOps/bloodhound-cli/releases/latest/download/bloodhound-cli-linux-amd64.tar.gz \
    || return 1
  tar -xvzf bloodhound-cli-linux-amd64.tar.gz || return 1
  rm -f bloodhound-cli-linux-amd64.tar.gz
  sudo ./bloodhound-cli install
}

# Machine-specific overrides (not tracked in dotfiles)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
