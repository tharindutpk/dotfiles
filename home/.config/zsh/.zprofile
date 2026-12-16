# Login shells: every new Ghostty or iTerm2 tab, and the shell Zed reads its
# environment from. Runs after /etc/zprofile (macOS's path_helper), so the
# PATH order set here sticks.

# No duplicates: when a directory is listed twice, the first one wins.
typeset -U path PATH

# Prepended in this order, like fish_add_path in config.fish. (N-/) skips a
# directory that doesn't exist yet, e.g. ~/go/bin before Go is installed.
path=(
  ~/.local/bin(N-/)
  ~/.cargo/bin(N-/)
  ~/go/bin(N-/)
  /opt/homebrew/bin(N-/)
  /opt/homebrew/sbin(N-/)
  /opt/homebrew/opt/curl/bin(N-/)
  /Applications/Ghostty.app/Contents/MacOS(N-/)
  $path
)

# Docker Desktop's CLI tools, appended (fish_add_path -a). If Docker Desktop
# writes its own block into ~/.zprofile, zsh never reads that file, because
# ZDOTDIR points here, so this line is the one that counts.
path+=(~/.docker/bin(N-/))

# mise shims, for shells that never read .zshrc: Zed, Neovim's jobs, scripts.
# Interactive shells run the full `mise activate` in .zshrc, which takes the
# shims back off PATH.
command -v mise >/dev/null && eval "$(mise activate zsh --shims)"
