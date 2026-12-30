# >>> ghost-complete initialize >>>
# !! Contents within this block are managed by 'ghost-complete install' !!
if [[ -f '/Users/juliovedovatto/.config/ghost-complete/shell/init.zsh' ]]; then
  builtin source '/Users/juliovedovatto/.config/ghost-complete/shell/init.zsh'
else
  echo "ghost-complete: init script missing: "'/Users/juliovedovatto/.config/ghost-complete/shell/init.zsh' >&2
  echo "ghost-complete: run 'ghost-complete install' to restore it" >&2
fi
# <<< ghost-complete initialize <<<
# --- PATH and environment ---
typeset -U path PATH  # drop duplicate entries
export PATH="$HOME/.bin:$HOME/bin:$HOME/.local/bin:/usr/local/bin:/opt/homebrew/opt/openjdk/bin:$PATH"
export CPPFLAGS="-I/opt/homebrew/opt/openjdk/include"
export HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1
export HOMEBREW_NO_AUTO_UPDATE=1

# --- Oh My Zsh ---
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""  # prompt comes from oh-my-posh below
DISABLE_MAGIC_FUNCTIONS="true"  # avoids mangled pasted URLs

plugins=(
  zsh-autosuggestions
  zsh-syntax-highlighting
  history-substring-search
)
source "$ZSH/oh-my-zsh.sh"
unset ZSH_AUTOSUGGEST_USE_ASYNC

# --- Node (fnm) ---
# Switches Node version when a folder (or its parent) has .nvmrc/.node-version.
eval "$(fnm env --use-on-cd --version-file-strategy=recursive --resolve-engines=false --shell zsh)"

# --- pyenv ---
export PYENV_ROOT="$HOME/.pyenv"
eval "$(pyenv init - --no-rehash zsh)"

# --- Prompt (oh-my-posh) ---
# Aliases live in ~/.oh-my-zsh/custom/aliases.zsh; both link to ~/Projects/dotfiles.
# Apple Terminal: hide its name so oh-my-posh uses truecolor.
[[ $TERM_PROGRAM == "Apple_Terminal" ]] && export TERM_PROGRAM=AppleTerminalTC
eval "$(oh-my-posh init zsh --config "$HOME/.config/oh-my-posh/theme.json")"
# Redraw the prompt when the window is resized, so its right side stays aligned.
TRAPWINCH() {
  if zle && (( $+functions[_omp_get_prompt] )); then
    eval "$(_omp_get_prompt primary --eval)"
    zle reset-prompt
  fi
}

# ghost-complete misses window resizes while it starts, leaving the shell at the
# wrong width. Copy the real size from the outer terminal before the first
# prompt, then have ghost-complete re-read it once it has settled.
if [[ "$(ps -o comm= -p $PPID)" == *ghost-complete ]]; then
  () {
    local -a size
    size=( $(stty -f "/dev/${$(ps -o tty= -p $PPID)// /}" size 2>/dev/null) )
    (( $#size == 2 && size[1] > 0 && size[2] > 0 )) && stty rows $size[1] cols $size[2]
  }
  (
    for delay in 0.5 1; do
      sleep $delay
      [[ "$(ps -o comm= -p $PPID)" == *ghost-complete ]] && kill -WINCH $PPID
      sleep 0.1
      kill -WINCH $$  # redraw, in case the resize landed mid-prompt
    done
  ) </dev/null &>/dev/null &!
fi

# >>> ghost-complete shell integration >>>
# !! Contents within this block are managed by 'ghost-complete install' !!
source '/Users/juliovedovatto/.config/ghost-complete/shell/ghost-complete.zsh'
# <<< ghost-complete shell integration <<<
