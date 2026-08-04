# dotfiles

Personal toolbox for fresh Linux installs.

## What it sets up

- **zsh** (set as default shell)
- **oh-my-zsh**
- **zsh-autosuggestions** and **zsh-syntax-highlighting** plugins
- Symlinks `zsh/.zshrc` → `~/.zshrc` (existing file is backed up as `~/.zshrc.pre-dotfiles`)

Supports apt, dnf, pacman and zypper based distros.

## Install

```sh
git clone https://github.com/helidem/dotfiles ~/dotfiles
~/dotfiles/install.sh
exec zsh
```

Re-running `install.sh` is safe — it skips anything already done.

## Layout

```
dotfiles/
├── install.sh      # bootstrap script (idempotent)
├── zsh/
│   └── .zshrc      # symlinked to ~/.zshrc
└── README.md
```

## Machine-specific config

Anything local to one machine (secrets, work stuff, one-off paths) goes in
`~/.zshrc.local` — it's sourced at the end of `.zshrc` but never tracked in git.

## Adding more

- **Zsh plugin**: add a `clone_plugin` line in `install.sh`, then add its name
  to `plugins=(...)` in `zsh/.zshrc`.
- **New dotfile**: put it in the repo, add a `link` line in `link_dotfiles`.
