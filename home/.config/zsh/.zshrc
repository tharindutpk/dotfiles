# Interactive shells only. PATH and mise shims are set in .zprofile; variables
# every zsh needs are in ~/.zshenv.

# --- Behave like bash when you paste commands --------------------------------
setopt INTERACTIVE_COMMENTS   # `cmd  # note` runs instead of erroring on the #
setopt NO_NOMATCH             # pass an unmatched glob through as-is, like bash,
                              # so `uv add fastapi[standard]` and URLs with ?
                              # work without quotes
setopt AUTO_CD                # type a directory's name to cd into it, as in fish
setopt NO_BEEP

# zsh switches to vi keys when EDITOR contains "vi". Keep emacs keys (Ctrl-A,
# Ctrl-E, Ctrl-W...) as in fish and bash.
bindkey -e

# Ctrl-W and Alt-Backspace stop at a / instead of deleting the whole path.
WORDCHARS=${WORDCHARS//\/}

# --- History -----------------------------------------------------------------
# Kept in ~/.local/state, not in ZDOTDIR: ~/.config/zsh links into the repo.
HISTFILE=$XDG_STATE_HOME/zsh/history
HISTSIZE=100000
SAVEHIST=100000
[[ -d ${HISTFILE:h} ]] || mkdir -p ${HISTFILE:h}
setopt INC_APPEND_HISTORY     # save each command as it runs, so new tabs see it
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE      # start a command with a space to keep it out
setopt HIST_REDUCE_BLANKS

# Up and Down search history for what you've typed so far, as in fish.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# --- Functions and completion -----------------------------------------------
# Like fish's functions/: one file per function in ~/.config/zsh/functions,
# loaded the first time you call it. A new file there works in new shells.
fpath=(
  $ZDOTDIR/functions
  ~/.docker/completions(N-/)
  /opt/homebrew/share/zsh/site-functions(N-/)
  $fpath
)
autoload -Uz $ZDOTDIR/functions/*(N:t)

# compinit is usually the slowest part of zsh start-up. Run its full check at
# most once a day and load the cached result in between. The cache sits in
# ~/.cache, out of the repo.
autoload -Uz compinit
() {
  setopt local_options extended_glob
  local dump=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump
  [[ -d ${dump:h} ]] || mkdir -p ${dump:h}
  if [[ -n $dump(#qN.mh-24) ]]; then
    compinit -C -d $dump
  else
    compinit -d $dump
    touch $dump
  fi
}
zstyle ':completion:*' menu select                   # arrow keys through matches
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'  # case-insensitive, as in fish
zstyle ':completion:*:default' list-colors ''        # color files in the Tab menu

# --- Tools -------------------------------------------------------------------
# mise: puts each project's Node and Go on PATH, re-checked at every prompt.
command -v mise >/dev/null && eval "$(mise activate zsh)"

# fzf: Ctrl-R fuzzy history, Ctrl-T to insert a file path, Alt-C to cd.
command -v fzf >/dev/null && source <(fzf --zsh)

# --- Shortcuts ---------------------------------------------------------------
# Aliases instead of fish's abbreviations: same names, but they don't expand
# on the command line before running.
alias cfg='cd ~/.config'
alias dls='cd ~/.dotfiles'
alias cn='cd ~/.dotfiles/home/.config/nvim'
alias obs='cd ~/Notes/obsidian'

# --- Prompt and plugins: from Homebrew, no plugin manager --------------------
# Grey suggestions from history as you type; Right arrow or Ctrl-E accepts.
[[ -r /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] &&
  source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

command -v starship >/dev/null && eval "$(starship init zsh)"

# Must stay last: it wraps every key binding defined above.
[[ -r /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
