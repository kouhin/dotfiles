# -*- mode: shell-script -*- #

# ─── Shell Options ────────────────────────────────────────────────
setopt AUTO_CD

# ─── History ──────────────────────────────────────────────────────
HISTFILE="${HOME}/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt hist_ignore_all_dups hist_expand share_history

# ─── Environment ──────────────────────────────────────────────────
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8
export TERM=xterm-256color
export MANPATH="/usr/local/man:${MANPATH}"
export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock

# ─── PATH ─────────────────────────────────────────────────────────
typeset -U path

export BUN_INSTALL="$HOME/.bun"

path=(
  $HOME/.bin
  $HOME/.local/bin
  $HOME/.rd/bin
  $HOME/.cargo/bin
  $BUN_INSTALL/bin
  /opt/homebrew/bin
  /opt/homebrew/sbin
  /usr/local/sbin
  $path
)

# ─── Bootstrap (first-run only) ──────────────────────────────────
if ! (( $+commands[sheldon] )); then
  # Keep Sheldon and its shared-library dependencies managed together.
  if (( $+commands[brew] )); then
    brew install sheldon
  else
    curl --proto '=https' -fLsS https://rossmacarthur.github.io/install/crate.sh \
      | bash -s -- --repo rossmacarthur/sheldon --to ~/.local/bin
  fi
fi

if [[ ! -e ~/.config/sheldon/plugins.toml ]]; then
  mkdir -p ~/.config/sheldon
  ln -sf "${${(%):-%x}:A:h}/sheldon/plugins.toml" ~/.config/sheldon/plugins.toml
fi

if [[ ! -e ~/.config/starship.toml ]]; then
  mkdir -p ~/.config
  curl -fsSL -o ~/.config/starship.toml https://starship.rs/presets/toml/pure-preset.toml
fi

[[ ! -d $HOME/.tmux/plugins/tpm ]] && \
  git clone --depth 1 https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# ─── Plugins ──────────────────────────────────────────────────────
eval "$(sheldon source)"

# ─── Tool Initialization ─────────────────────────────────────────
if (( $+commands[mise] )); then
  if [[ -t 0 && -t 1 ]] && (( $+functions[zsh-defer] )); then
    zsh-defer -m -p -r -c 'eval "$(mise activate zsh)"'
  else
    # Commands launched through `zsh -ic` do not enter ZLE, so activate eagerly.
    eval "$(mise activate zsh)"
  fi
fi

(( $+commands[luarocks] ))  && eval "$(luarocks path --bin)"
[[ -s "$HOME/.bun/_bun" ]] && source "$HOME/.bun/_bun"

# ─── Aliases ──────────────────────────────────────────────────────
alias ddup='sheldon lock --update && brew bundle install --global --force-cleanup'
alias e='emacs -nw'
alias ls='ls -G'
alias l='ls -al'

# ─── Prompt ───────────────────────────────────────────────────────
eval "$(starship init zsh)"
