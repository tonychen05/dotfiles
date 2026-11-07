DISABLE_AUTO_UPDATE="true"
DISABLE_MAGIC_FUNCTION="true"
ZSH_DISABLE_COMPFIX="true"

# Keep PATH ordered and free of duplicates as other tools modify it.
typeset -U path PATH
path=(
  "$HOME/bin"
  "$HOME/.local/bin"
  /usr/local/bin
  $path
)

# Llama Environment Variables
source ~/.llama.env

export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"

if (( $+commands[gem] )); then
  # shortcut: Ruby 3.4 gem path; update after a Ruby major/minor upgrade.
  export GEM_HOME="${GEM_HOME:-$HOME/.local/share/gem/ruby/3.4.0}"
  if [[ -o interactive && "$GEM_HOME" == "$HOME"/.local/share/gem/ruby/* && -d /usr/lib/ruby/gems && ! -d "/usr/lib/ruby/gems/${GEM_HOME:t}" ]]; then
    print -ru2 -- "Ruby gem path may be outdated: run 'gem env user_gemhome', update GEM_HOME in ~/.zshrc, and reinstall try-cli if needed."
  fi
  [[ -n "$GEM_HOME" ]] && path=("$GEM_HOME/bin" $path)
fi

export GOPATH=$HOME/.go

export ZSH="$HOME/.oh-my-zsh"
export MANPAGER="nvim --cmd 'set laststatus=0 ' +'set statuscolumn= nowrap laststatus=0' +Man\!"

# --- PLUGINS ---
plugins=(
  sudo
  # web-search
  zsh-autosuggestions
  ssh-agent
  # Keep syntax highlighting last so it can wrap all preceding widgets.
  zsh-syntax-highlighting
)

# Starship renders the active Python virtualenv itself.
export VIRTUAL_ENV_DISABLE_PROMPT=1

zstyle :omz:plugins:ssh-agent quiet yes
zstyle :omz:plugins:ssh-agent lazy yes

source $ZSH/oh-my-zsh.sh

# ZSH History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory

# User configuration
export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi

# Compilation flags (only used by macOS toolchains).
if [[ $OSTYPE == darwin* ]]; then
  export ARCHFLAGS="-arch $(uname -m)"
fi

# Starship
if [[ -t 0 && -t 1 && -o zle ]]; then
  bindkey -v
  if (( $+commands[starship] )); then
    if [[ "${widgets[zle-keymap-select]#user:}" == "starship_zle-keymap-select" || \
          "${widgets[zle-keymap-select]#user:}" == "starship_zle-keymap-select-wrapped" ]]; then
      zle -N zle-keymap-select ""
    fi
    eval "$(starship init zsh)"
  fi
fi

# try-cli
if (( $+commands[try] )); then
  eval "$(try init)"
fi

# Yazi Shell Wrapper
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
	rm -f -- "$tmp"
}

# zoxide
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh --cmd cd)"
fi
alias nzo="~/.config/hypr/scripts/zoxide_openfiles_nvim.sh"

# fzf
if [[ -t 0 && -t 1 && -o zle ]] && (( $+commands[fzf] )); then
  eval "$(fzf --zsh)"
fi

# fzf with git by Junegunn
if [[ -t 0 && -t 1 && -o zle ]] && (( $+commands[fzf] )) && [[ -r "$HOME/.config/hypr/scripts/fzf-git.sh" ]]; then
  source "$HOME/.config/hypr/scripts/fzf-git.sh"
fi

# --- ALIASES ---
# For a full list of active aliases, run `alias`.
alias c='clear'
alias ff='fastfetch'

alias ls='eza -a --icons=always'
alias ll='eza -al --icons=always'
alias lt='eza -a --tree --level=1 --icons=always'

alias cat='bat --pager=never'

alias shutdown='systemctl poweroff'
alias vim="$EDITOR"
alias dots='cd ~/dotfiles/'

alias forticlient='/opt/forticlient/forticlient-cli'

# how: Generate exact shell command from natural language; reasoning off; no execution; globbing disabled; inserts into buffer
# Adapted from github/iannuttall
how() {
  emulate -L zsh
  setopt NO_GLOB
  local query="$*"
  local prompt="You are a command line expert. The user wants to run a command but they don't know how. Here is what they asked: ${query}. Return ONLY the exact shell command needed. Do not prepend with an explanation, no markdown, no code blocks - just return the raw command you think will solve their query."
  codex exec --model gpt-5.4-mini --skip-git-repo-check --sandbox read-only --output-last-message /dev/stdout "$prompt" 2>/dev/null
}

# zprof

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/home/tony/google-cloud-sdk/path.zsh.inc' ]; then . '/home/tony/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/home/tony/google-cloud-sdk/completion.zsh.inc' ]; then . '/home/tony/google-cloud-sdk/completion.zsh.inc'; fi
