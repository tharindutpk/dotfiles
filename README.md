# dotfiles

macOS setup — fish, Ghostty, tmux, Neovim, mise, yazi, lazygit, Zed — managed
with GNU Stow.

## Install

On a new Mac, in the default shell (zsh):

```sh
# Homebrew, which also installs Apple's command line tools, git included
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"

# Sign in to GitHub and clone over HTTPS: a new Mac has no SSH key yet
brew install gh
gh auth login
gh repo clone tharindutpk/dotfiles ~/.dotfiles

~/.dotfiles/install.sh
```

`install.sh` installs everything in the `Brewfile`, links `home/` into
`$HOME`, installs Node, Go and corepack with mise, then Rust with rustup, plus
the rust-analyzer that Neovim uses. It is safe to re-run, though each run also
upgrades anything outdated.

Before linking, it moves any file already sitting where a link should go (an
app's first-run config, or the `~/.gitconfig` that `gh auth login` writes) to
`~/.dotfiles-backup/<date>/`, so Stow never stops on a conflict.

Apps (Ghostty, iTerm2, Zed, Docker Desktop) are installed by hand; only their
settings live here.

After it finishes:

- Make fish the login shell: `install.sh` prints the two commands.
- Open Neovim once, so it installs its plugins.
- Open Zed once, so it installs the Kanagawa theme extension.

## How the linking works

`home/` mirrors `$HOME`: `home/.gitconfig` becomes `~/.gitconfig`, and
`home/.config/nvim` becomes `~/.config/nvim`.

Stow **folds**: each `~/.config/<app>` is a single symlink to its directory
here, so a file you create under it is already in the repo. Stow only folds a
directory that does not exist yet, which is why `install.sh` runs
`mkdir -p ~/.config` first — otherwise it would link all of `~/.config` into
this repo.

After adding a new app directory under `home/`:

```sh
stow -R --ignore='\.DS_Store' -t ~ home
```

## What is not committed

State that apps write into their own config directories — see `.gitignore`.
The rule is: commit inputs, ignore outputs. `nvim-pack-lock.json` is the
exception that proves it: Neovim writes it, but it pins plugin revisions that
nothing else can rebuild, so it is committed.

Machine-specific git settings go in `~/.gitconfig.local`, which
`.gitconfig` includes and git never sees.
