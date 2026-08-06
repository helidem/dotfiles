# dotfiles

Personal toolbox for fresh Linux installs.

## What it sets up

- **zsh** (set as default shell)
- **oh-my-zsh**
- **zsh-autosuggestions** and **zsh-syntax-highlighting** plugins
- **tmux**, configured to always run zsh inside every pane
- Symlinks `zsh/.zshrc` → `~/.zshrc` and `tmux/.tmux.conf` → `~/.tmux.conf`
  (an existing file is backed up as e.g. `~/.zshrc.pre-dotfiles`)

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
├── tmux/
│   └── .tmux.conf  # symlinked to ~/.tmux.conf
└── README.md
```

## tmux

`default-shell` is resolved at config-load time by probing `/usr/bin/zsh`,
`/bin/zsh` and `/usr/local/bin/zsh`, so panes run zsh even when tmux itself was
started from bash or from a system where `$SHELL` isn't zsh. `default-command`
is left empty on purpose — tmux then launches `default-shell` as a *login*
shell, so `~/.zshrc` applies everywhere.

Handy defaults: mouse on, 50k lines of scrollback, windows/panes numbered from
1 and renumbered on close, vi copy-mode keys, splits inherit the current
directory, and `prefix + r` reloads the config.

## Machine-specific config

Anything local to one machine (secrets, work stuff, one-off paths) goes in
`~/.zshrc.local` — it's sourced at the end of `.zshrc` but never tracked in git.
Same idea for tmux: `~/.tmux.conf.local` is sourced last if it exists.

## Adding more

- **Zsh plugin**: add a `clone_plugin` line in `install.sh`, then add its name
  to `plugins=(...)` in `zsh/.zshrc`.
- **New dotfile**: put it in the repo, add a `link` line in `link_dotfiles`.
