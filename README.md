# dotfiles

Personal toolbox for fresh Linux installs.

## What it sets up

- **zsh** (set as default shell)
- **oh-my-zsh**
- **zsh-autosuggestions** and **zsh-syntax-highlighting** plugins
- **tmux**, configured to always run zsh inside every pane
- **zellij** (latest release, installed to `~/.local/bin`)
- **JetBrainsMono Nerd Font** (installed to `~/.local/share/fonts` — select
  *JetBrainsMono Nerd Font* in your terminal emulator)
- **MATE Terminal profile** "Zellij" (if `mate-terminal` is installed, e.g.
  Parrot OS): runs zellij on open, uses JetBrainsMono Nerd Font 12, and is set
  as the default profile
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

### Copying

`prefix + [` enters copy mode, **Space** starts the selection, **Enter** copies
and exits (`v` / `y` do the same). `C-v` toggles a block selection. With the
mouse: drag to select, double-click a word, triple-click a line — each copies on
release. Hold **Shift** while dragging to bypass tmux and use your terminal's
own selection.

Copied text goes to the real system clipboard by two independent routes, so at
least one works anywhere:

- `set-clipboard on` makes tmux emit OSC 52, which reaches the clipboard through
  the terminal — including over SSH. tmux's default (`external`) does *not* do
  this, which is why copy-mode copies otherwise seem to vanish.
- If `wl-copy`, `xclip`, `xsel` or `pbcopy` is present it's piped to as well.
  `install.sh` installs `wl-clipboard` on Wayland or `xclip` on X11, and skips
  it on headless machines where OSC 52 is the only option anyway.

## MATE Terminal

`install.sh` writes the profile with `gsettings`, so it must be run from inside
the MATE desktop session (not over SSH) — otherwise the step is skipped with a
warning. Your other profiles are kept: switch back under *Edit → Profiles*, or
run `gsettings set org.mate.terminal.global default-profile default`.

## Shell functions

- `install_bh` — installs BloodHound CE: starts Docker, downloads the latest
  `bloodhound-cli` into `~/bloodhound` and runs `sudo ./bloodhound-cli install`.
  The CLI stays there for later use (`bloodhound-cli up`, `down`, `resetpwd`…).

## Machine-specific config

Anything local to one machine (secrets, work stuff, one-off paths) goes in
`~/.zshrc.local` — it's sourced at the end of `.zshrc` but never tracked in git.
Same idea for tmux: `~/.tmux.conf.local` is sourced last if it exists.

## Adding more

- **Zsh plugin**: add a `clone_plugin` line in `install.sh`, then add its name
  to `plugins=(...)` in `zsh/.zshrc`.
- **New dotfile**: put it in the repo, add a `link` line in `link_dotfiles`.
