# dotfiles

macOS and Linux setup — zsh with Starship, Ghostty, tmux, Neovim, mise, yazi,
lazygit, Zed — managed with GNU Stow. Homebrew installs the tools on both, so
each machine gets the same versions.

## Install

On a new Mac, in the default shell (zsh):

```sh
# Homebrew, which also installs Apple's command line tools, git included
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"

# A new SSH key for this machine, named after its hostname (see "SSH keys"
# below). Set a passphrase; ssh-add stores it in the login Keychain.
machine=$(scutil --get LocalHostName)
mkdir -p -m 700 ~/.ssh
ssh-keygen -t ed25519 -C "$USER@$machine $(date +%Y-%m)" -f ~/.ssh/id_ed25519
cat > ~/.ssh/config <<'EOF'
IgnoreUnknown UseKeychain
AddKeysToAgent yes
UseKeychain yes
EOF
chmod 600 ~/.ssh/config
ssh-add --apple-use-keychain ~/.ssh/id_ed25519

# Sign in to gh (API only), upload the key, and clone over SSH
brew install gh
gh auth login -h github.com -p ssh -w --skip-ssh-key -s admin:public_key
gh ssh-key add ~/.ssh/id_ed25519.pub --title "$machine"
ssh -T git@github.com   # accept only SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU
git clone git@github.com:tharindutpk/dotfiles.git ~/.dotfiles

~/.dotfiles/install.sh
```

On Linux (Ubuntu, Debian, Fedora or Arch), in any shell:

```sh
# git and gh from the distro, only to clone; Homebrew's versions take over after
sudo apt install git gh openssh-client   # Fedora: sudo dnf install git gh openssh-clients
                                         # Arch:   sudo pacman -S git github-cli openssh

# A new SSH key for this machine, named after its hostname (see "SSH keys" below)
machine=$(hostname -s)
mkdir -p -m 700 ~/.ssh
ssh-keygen -t ed25519 -C "$USER@$machine $(date +%Y-%m)" -f ~/.ssh/id_ed25519

gh auth login -h github.com -p ssh -w --skip-ssh-key -s admin:public_key
gh ssh-key add ~/.ssh/id_ed25519.pub --title "$machine"
ssh -T git@github.com   # accept only SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU
git clone git@github.com:tharindutpk/dotfiles.git ~/.dotfiles

~/.dotfiles/install.sh
```

On Linux, `install.sh` first uses the distro's package manager (it asks for
your password) to install Homebrew's build tools, zsh, and on a desktop a
clipboard tool for Neovim. The rest is the same on both systems.

`install.sh` installs everything in the `Brewfile`, links `home/` into
`$HOME`, installs Node, Go and corepack with mise, then Rust with rustup, plus
the rust-analyzer that Neovim uses. It is safe to re-run, though each run also
upgrades anything outdated.

Before linking, it moves any file already sitting where a link should go (an
app's first-run config, or a `~/.gitconfig` left by an earlier setup) to
`~/.dotfiles-backup/<date>/`, so Stow never stops on a conflict.

Apps (Ghostty, iTerm2, Zed, Docker Desktop) are installed by hand; only their
settings live here.

After it finishes:

- If zsh is not your login shell yet, run the `chsh` command it prints, then
  log out and back in.
- Open Neovim once, so it installs its plugins.
- Open Zed once, so it installs the Kanagawa theme extension.

## How the linking works

`home/` mirrors `$HOME`: `home/.gitconfig` becomes `~/.gitconfig`, and
`home/.config/nvim` becomes `~/.config/nvim`.

`home/.zshenv` sets `ZDOTDIR`, so the rest of the zsh config lives in
`~/.config/zsh`. History goes to `~/.local/state/zsh` and the completion
cache to `~/.cache/zsh`, so neither ends up in the repo. PATH is set in
`.zprofile`; most Linux terminals start non-login shells that skip it, so
`.zshrc` loads it for them.

Nothing in the config names a Homebrew location: `.zprofile` finds Homebrew in
`/opt/homebrew`, `/usr/local` or `/home/linuxbrew/.linuxbrew`, and the zsh
plugins also load from the distro's packages when Homebrew is not installed.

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

## SSH keys

Your own repos use SSH: clone them with `gh repo clone` (set to SSH by
`gh auth login -p ssh`) or a `git@github.com:` URL. Pushes to GitHub always go
over SSH, since `.gitconfig` sends a push to an `https://github.com/` remote
over SSH. Reads are left alone, so public repos still clone over plain HTTPS
on any network. There is no HTTPS credential helper, so git never stores a
GitHub token; `gh` keeps its own for API calls.

Each machine gets its own key, made on that machine and never copied. The key
comment and its GitHub title come from the machine's hostname, so set that
first (on a Mac: System Settings, General, Sharing, Local hostname). Name
machines `<model><size>-<chip>` or what you call them, e.g. `mbp14-m2pro`.
Then `gh ssh-key list` and a server's `authorized_keys` show which machine each
key belongs to, and retiring or reinstalling a machine means deleting one key:

```sh
gh ssh-key list
gh ssh-key delete <id>
```

`~/.ssh` is not in this repo.
