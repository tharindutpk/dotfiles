# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/tharindu/.docker/bin"
# End of Docker Desktop section.

set -g fish_greeting
set -gx EDITOR nvim
set -gx XDG_CONFIG_HOME $HOME/.config
set -gx XDG_STATE_HOME $HOME/.local/state

fish_add_path -g ~/.local/bin ~/.cargo/bin ~/go/bin \
  /opt/homebrew/bin /opt/homebrew/sbin /opt/homebrew/opt/curl/bin \
  /Applications/Ghostty.app/Contents/MacOS

if status is-interactive
  mise activate fish | source

  # Fuzzy Ctrl-R history, Ctrl-T to insert a file path, Alt-C to cd.
  fzf --fish | source

  abbr -a cfg 'cd ~/.config'
  abbr -a dls 'cd ~/.dotfiles'
  abbr -a cn 'cd ~/.dotfiles/home/.config/nvim'
  abbr -a obs 'cd ~/Notes/obsidian'
else
  mise activate fish --shims | source
end
