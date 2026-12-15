# Sets "l" and "ll" for long list
alias l="eza --long --git --tree --level=1 --classify --all \
  --group-directories-first --header --group"
alias ll="eza --long --git --tree --level=2 --classify --all \
  --group-directories-first --header --group \
  --ignore-glob='node_modules*|dist|.parcel-cache*|.git|undodir'"
alias lll="eza --long --git --tree --level=3 --classify --all \
  --group-directories-first --header --group \
  --ignore-glob='node_modules*|dist|.parcel-cache*|.git|undodir'"
alias llll="eza --long --git --tree --level=4 --classify --all \
  --group-directories-first --header --group \
  --ignore-glob='node_modules*|dist|.parcel-cache*|.git|undodir'"
alias lllll="eza --long --git --tree --level=5 --classify --all \
  --group-directories-first --header --group \
  --ignore-glob='node_modules*|dist|.parcel-cache*|.git|undodir'"

export EDITOR="nvim"                  # Sets neovim as editor
alias vi="nvim"                       # Opens neovim instead of vim
alias vim="nvim"                      # Opens neovim instead of vim

setopt CORRECT                        # Allows command line correction
setopt CORRECT_ALL                    # Allows command line correction
setopt EXTENDED_HISTORY               # Saves timestamp
setopt HIST_EXPIRE_DUPS_FIRST         # Expires duplicates first
setopt HIST_FIND_NO_DUPS              # Ignore duplicates when searching
setopt HIST_IGNORE_DUPS               # Do not store duplicates
setopt HIST_REDUCE_BLANKS             # Remove blank lines from history
setopt INC_APPEND_HISTORY             # Appends commands as they are typed
setopt NO_CASE_GLOB                   # Sets case-insensitive globbing
setopt PROMPT_SUBST                   # Allows prompt substitution
setopt SHARE_HISTORY                  # Shares history between zsh sessions

SAVEHIST=2000                         # Sets history size

# The prompt, rebuilt before every line (26.1213–1214):
#   [26.1214.1421.05] travishorton@th-mbp eduroam ~/code/praxis (main*+);
# · [YY.MMDD.HHMM.SS] = when this prompt was drawn (i.e. when the last command finished)
# · user@host tells the Mac and kasi apart
# · Wi-Fi name (Mac only), black on yellow. Needs a one-time `sudo ipconfig setverbose 1`
#   (macOS hides the name otherwise; an update may undo it → shows <redacted>)
# · git branch inside a repo; * = unstaged changes, + = staged changes
autoload -Uz add-zsh-hook vcs_info
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' formats ' (%b%u%c)'
zstyle ':vcs_info:git:*' actionformats ' (%b|%a%u%c)'   # e.g. (main|rebase*) mid-rebase

# `pt` flips this shell between the plain prompt ("travishorton@th-mbp ~; ") and the full one.
# Per shell: every new tab starts PLAIN (default flipped 26.1215).
_prompt_plain=1
pt() { (( _prompt_plain ^= 1 )) }

_build_prompt() {
  if (( _prompt_plain )); then PS1="%n@%m %~; "; return; fi
  vcs_info
  local ssid=""
  if [[ $OSTYPE == darwin* ]]; then
    ssid=${$(ipconfig getsummary en0 2>/dev/null | awk -F ' SSID : ' '/ SSID : /{print $2; exit}')}
    ssid=${ssid//\%/%%}   # a literal % in a network name would break the prompt
    [[ -n $ssid ]] && ssid=" %K{yellow}%F{black}$ssid%f%k"
  fi
  local git=${vcs_info_msg_0_//\%/%%}   # same guard for branch names
  # blank line above, info line, then you type on a fresh line below it
  PS1=$'\n'"[%D{%y.%m%d.%H%M.%S}] %n@%m$ssid %~$git;"$'\n'
}
add-zsh-hook precmd _build_prompt

# show autocomplete options
source ~/.config/zsh-autocomplete/zsh-autocomplete.plugin.zsh
# Ctrl-R = zsh's own history search. The updated plugin replaces it with an async
# history menu that never appears in Terminal.app; the leading dot names the builtin.
bindkey '^R' .history-incremental-search-backward
setopt globdots

# don't expand path
zstyle ':completion:*' keep-prefix true

#Aliases
alias zshrc="vim ~/.zshrc"                         # Easy vim zshrc
alias vimrc="vim ~/.config/nvim/init.lua"          # Easy vim vimrc
alias zs="source ~/.zshrc"                         # Easy zshrc source

alias ga="git add -Ap"                             # Git add
alias gc="git commit"                              # Git commit
alias gp="git push"                                # Git push
alias gb="git branch -a"                           # Show git branches
alias gg="git graph"                               # Git push
alias gco="git checkout"                           # Git checkout

# Gets rid of all the .DS_Store files. A FUNCTION, not an alias: wake_up calls it,
# and zsh expands aliases only when a function is DEFINED — an alias defined
# below wake_up would have been "command not found" at run time.
cleanupds () {
  fd -E Library -H '^\.DS_Store$' -tf -X rm -v
}
update_git_plugins () {
  git -C ~/.config/zsh-autocomplete pull
  git -C ~/.config/base16-shell pull
}
update_language_toolchains () {
  rustup update
  pipx upgrade-all
  npm update -g
}

# nvim --headless '+Lazy! update' +qa  → the BANG makes Lazy run SYNCHRONOUSLY;
# without it, +qa quits before the update finishes. Placed after brew so plugins
# update against the newest neovim. Undo a bad update with:
#   git -C ~/.config/nvim checkout lazy-lock.json   then  :Lazy restore
wake_up() {
  setopt local_options xtrace   # like set -x, but switches itself off when the function ends
  cleanupds
  brew update
  brew upgrade --greedy
  brew cleanup
  update_git_plugins
  update_language_toolchains
  nvim --headless '+Lazy! update' +qa
  unsetopt xtrace
  blog
}

alias rg="nocorrect rg"
alias cat="bat"

export PATH=$PATH:~/zig:~/.bin

# Fun stuff
alias weather="curl wttr.in/83704\?m"
alias playdf="open ~/Applications/Wineskin/df.app"
alias pip="pip3"


# Created by `pipx` on 2024-12-14 03:17:25
export PATH="$PATH:/Users/travishorton/.local/bin"

# Base16 Shell
BASE16_SHELL="$HOME/.config/base16-shell/"
if (( $(date +%H) >= 7 && $(date +%H) < 19 )); then
  BASE16_DEFAULT_THEME="gruvbox-light-medium"
else
  BASE16_DEFAULT_THEME="gruvbox-dark-medium"
fi
[ -n "$PS1" ] && \
    [ -s "$BASE16_SHELL/profile_helper.sh" ] && \
        source "$BASE16_SHELL/profile_helper.sh"

eval "$(zoxide init --cmd cd zsh)"
