export ZSH="$HOME/.oh-my-zsh"

plugins=(
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

HISTFILE=~/.zsh_history
HISTSIZE=32768
SAVEHIST=32768

setopt interactivecomments

export PATH="$HOME/.local/bin:$PATH"

export MANROFFOPT="-c"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export BAT_THEME=ansi

if command -v omarchy-launch-editor >/dev/null 2>&1; then
  export EDITOR="omarchy-launch-editor --inline"
else
  export EDITOR=nvim
fi
export SUDO_EDITOR="$EDITOR"
export BROWSER=zen-browser

alias ls='eza --icons --color=auto --group-directories-first'
alias ll='eza -l --icons --color=auto --group-directories-first'
alias la='eza -la --icons --color=auto --group-directories-first'
alias dev='cd ~/dev'
alias notes='cd ~/notes'
alias home='cd ~/'
alias zshconfig='nvim ~/.zshrc'
alias claude-dio='CLAUDE_CONFIG_DIR="$HOME/.claude-dio" "$HOME/.local/bin/claude"'
alias kanata-start='systemctl --user enable --now kanata.service'
alias kanata-stop='systemctl --user disable --now kanata.service'

teach-new() {
  if [[ -z "$1" ]]; then
    echo "usage: teach-new <course name>" >&2
    return 1
  fi
  local d="$HOME/notes/Teach/$1"
  mkdir -p "$d/notebook" || return 1
  [[ -f "$d/notebook/Log.md" ]] || : > "$d/notebook/Log.md"
  cd "$d"
}

# Claude Code in the "claude" tmux session, which dictate-to-claude types
# into, opened in the phone-call skill with replies read aloud by claude-tts.
# Starts in the current directory; arguments go to claude. Only one session
# exists at a time, so a running one in another directory is left alone
# instead of being attached from the wrong place.
cct() {
  if tmux has-session -t claude 2>/dev/null; then
    local dir
    dir=$(tmux display-message -p -t claude '#{pane_current_path}')
    if [[ "$dir" != "$PWD" ]]; then
      echo "Claude Code is already running in $dir" >&2
      echo "Exit it there, or run: tmux kill-session -t claude" >&2
      return 1
    fi
  else
    # Warm up the voice daemon so the first reply is not delayed by loading.
    systemctl --user start --no-block claude-tts
    tmux new-session -d -s claude -c "$PWD" -- claude "$@" \
      --settings '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"claude-tts hook"}]}]}}' \
      /phone-call || return 1
  fi

  if [[ -n "$TMUX" ]]; then
    tmux switch-client -t claude
  else
    tmux attach-session -t claude
  fi
}

eval "$(mise activate zsh)"
eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
source <(fzf --zsh)
