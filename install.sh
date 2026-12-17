#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

os=$(uname -s)
case "$os" in
Darwin | Linux) ;;
*)
  echo "unsupported OS: $os (macOS and Linux only)" >&2
  exit 1
  ;;
esac

if [ "$os" = Linux ]; then
  echo "==> system packages"
  # Homebrew's build tools, plus zsh itself: the login shell comes from the
  # distro, so it is listed in /etc/shells and keeps working even if Homebrew
  # breaks. On a desktop, a clipboard tool lets Neovim's "+ register reach the
  # system clipboard; over ssh, Neovim uses the terminal's (OSC 52) instead.
  pkgs=(curl file git zsh)
  if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    pkgs+=(wl-clipboard)
  elif [ -n "${DISPLAY:-}" ]; then
    pkgs+=(xclip)
  fi

  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y build-essential procps "${pkgs[@]}"
  elif command -v dnf >/dev/null 2>&1; then
    # Fedora names the group development-tools; RHEL and CentOS, "Development Tools".
    sudo dnf group install -y development-tools ||
      sudo dnf group install -y "Development Tools"
    sudo dnf install -y procps-ng "${pkgs[@]}"
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm base-devel procps-ng "${pkgs[@]}"
  else
    echo "no apt-get, dnf or pacman found. Install a C compiler, make, procps," >&2
    echo "${pkgs[*]} with your package manager, then re-run this script." >&2
    exit 1
  fi
fi

echo "==> homebrew"
# Puts brew on this shell's PATH from wherever the official installer puts it:
# Apple silicon, Intel Mac, or Linux. Also covers a fresh install, which is not
# on PATH yet.
load_brew() {
  local prefix
  for prefix in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
    if [ -x "$prefix/bin/brew" ]; then
      eval "$("$prefix/bin/brew" shellenv)"
      return 0
    fi
  done
  return 1
}

if ! load_brew; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew || {
    echo "Homebrew was installed, but brew is not in any of the usual places" >&2
    exit 1
  }
fi

# Runs before stow, because this is what installs stow.
brew bundle --file=Brewfile

echo "==> symlinking"
# Stow folds any directory that does not exist yet. Pre-create the ones this
# repo shares with the rest of the system, so ~/.config stays a real directory
# and each app inside it folds into a single link instead.
mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.cargo"

# -R (restow) also clears links to files since deleted from the repo, so this
# line is safe to re-run. --ignore: stow does not read .gitignore, and a Finder
# .DS_Store in the repo collides with the real ~/.DS_Store and aborts the run.
# Stow stops at any file already sitting where one of its links should go: an
# app's first-run config, or the ~/.gitconfig that `gh auth login` writes. Move
# those aside first. Paths that already lead back into this repo are skipped,
# which on a re-run is all of them.
backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
find home -type f ! -name .DS_Store -print0 |
  while IFS= read -r -d '' src; do
    rel="${src#home/}"
    dest="$HOME/$rel"
    if { [ -e "$dest" ] || [ -L "$dest" ]; } && ! [ "$dest" -ef "$src" ]; then
      mkdir -p "$backup/$(dirname "$rel")"
      mv "$dest" "$backup/$rel"
      echo "moved aside: ~/$rel -> $backup/$rel"
    fi
  done

stow -R --ignore='\.DS_Store' -t "$HOME" home

echo "==> toolchains"
command -v mise >/dev/null 2>&1 || {
  echo "mise not found on PATH after brew bundle" >&2
  exit 1
}
mise install

echo "==> rust"
# --no-modify-path: .zprofile already puts ~/.cargo/bin on PATH, and the line
# rustup would otherwise add to zsh's startup files would land in this repo,
# since ~/.zshenv and ~/.config/zsh link here.
rustup="$HOME/.cargo/bin/rustup"
[ -x "$rustup" ] ||
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
# Neovim's Rust support (rustaceanvim) runs rust-analyzer.
"$rustup" component add rust-analyzer

# chsh only accepts shells listed in /etc/shells, so suggest the zsh from there.
login_zsh=$(grep -m1 -E '^(/usr)?/bin/zsh$' /etc/shells || true)
if [ "$(basename "${SHELL:-}")" = zsh ]; then
  echo "==> done. open a new terminal tab to load the zsh config."
else
  echo "==> done. make zsh your login shell, then log out and back in:"
  echo "     chsh -s ${login_zsh:-/bin/zsh}"
fi
