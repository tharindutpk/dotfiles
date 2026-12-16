# ~/.zshenv: read by every zsh, scripts and `zsh -c` included, so it only
# sets variables. The rest of the zsh config lives in ~/.config/zsh (ZDOTDIR).
#
# PATH is not set here. On macOS, /etc/zprofile runs path_helper after this
# file and would push Homebrew and ~/.local/bin behind /usr/bin. See .zprofile.

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_STATE_HOME="$HOME/.local/state"
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
export EDITOR=nvim
. "$HOME/.cargo/env"
