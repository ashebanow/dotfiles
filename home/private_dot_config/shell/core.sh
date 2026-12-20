# ~/.config/shell/core.sh — portable aliases/functions shared by zsh and bash
# and by every machine class. Plain POSIX shell; no zsh-vs-bash branches.

# -----------------------------------------------------
# General aliases, navigation, and utility functions
# -----------------------------------------------------

# Man pages in neovim
export MANPAGER='nvim +Man!'

# Claude Code runs on the owner's OAuth subscription and never an API key: the
# subscription is materially cheaper, and its terms forbid third-party tooling.
# There is no `ccode` alias any more — it existed only to blank the
# ANTHROPIC_API_KEY that secrets.sh used to export, and nothing exports a
# provider key now. Verified no other tool invoked it by name.

# Basic safety aliases
alias cls='clear'
alias cp='cp -vi'
alias cpv='rsync -avh --info=progress2'
alias diskspace='df -hl'
alias gst='git status -sb'
alias mkdir='mkdir -pv'
alias mv='mv -vi'
alias nano='vi'
alias vi='nvim'

# cd to the shared shell config (was cdzsh; the shared layer is no longer
# zsh-only)
alias cdshell="cd ~/.local/share/chezmoi/home/private_dot_config/shell"

# -----------------------------------------------------
# chezmoi — dotfiles manager
# -----------------------------------------------------

if command -v chezmoi &> /dev/null; then
  alias c='chezmoi'
  alias ca='chezmoi apply'
  alias cadd='chezmoi add'
  alias cdc="cd $HOME/.local/share/chezmoi"
  alias cdccfg="cd $HOME/.local/share/chezmoi/home/private_dot_config"
  alias cdclocal="cd $HOME/.local/share/chezmoi/home/private_dot_local"
  alias cdiff='chezmoi diff'
  alias ce='chezmoi edit'
  alias cea='chezmoi edit --apply'
  alias ci='chezmoi init'
fi

# -----------------------------------------------------
# nix aliases
# -----------------------------------------------------

# Where the nix-config flake that manages this machine lives. Resolved once at
# shell start by ~/.local/bin/nix-config-dir — the one place that knows the
# candidate locations (macOS dev layout, ~/nix-config, /etc/nixos) — and exported
# so `just`, the pi/hermes gateway wrapper (attribution.sh) and
# setup-zed-attribution read the same answer instead of each carrying its own
# copy of the list. A NIX_CONFIG_DIR set in the environment or by a parent
# process wins, so a worktree can be pointed at without editing this file.
export NIX_CONFIG_DIR="$("$HOME/.local/bin/nix-config-dir" 2>/dev/null || true)"

# Single-quoted so the variable expands at *use* time: an unset or empty
# NIX_CONFIG_DIR then fails with this message rather than cd-ing nowhere.
alias cdnix='cd "${NIX_CONFIG_DIR:?no nix-config checkout found — set NIX_CONFIG_DIR}"'

alias nhossw='nh os switch'
alias nhdwsw='nh darwin switch'
alias nhhmsw='nh home switch'

# -----------------------------------------------------
# Utility functions
# -----------------------------------------------------

# do sudo, or sudo the last command if no argument given
s() {
  if [[ $# == 0 ]]; then
    sudo $(fc -ln -1)
  else
    sudo "$@"
  fi
}

# starship — prompt (init in hooks.sh)
export STARSHIP_LOG=error
