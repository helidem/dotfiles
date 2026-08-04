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

# Machine-specific overrides (not tracked in dotfiles)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
