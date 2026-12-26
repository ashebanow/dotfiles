# ~/.config/shell/hooks.sh — tool-init wiring, keyed on $_SHELL_NAME
# Sourced by .zshrc (after zshrc.d: compinit must precede the compdef calls)
# and by .bashrc (after the bashrc.d loop, interactive shells only: the tv
# and fzf key bindings warn without line editing). Entrypoints set _SHELL_NAME;
# this file only substitutes it. Zero shell branches (audit 2026-09-01).

: "${_SHELL_NAME:=${SHELL##*/}}"   # fallback only; entrypoints set it explicitly

# direnv boot: prefer direnvis (nix-config BOX-472, the live-progress front for
# direnv — a drop-in, so every .envrc stays untouched) when the host has it;
# fall back to stock direnv hook. direnvis ships in programs.direnv.package on
# the NixOS hosts, so `command -v direnvis` is the test — the macs have no
# direnvis binary and keep the plain hook. NixOS also wires direnvis into
# /etc/zshrc; that eval runs BEFORE this file sources, so a bare `direnv hook`
# here would redefine _direnv_hook on top of it and shadow the wrapper.
if command -v direnvis >/dev/null 2>&1; then
  eval "$(direnvis hook "$_SHELL_NAME")"
elif command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook "$_SHELL_NAME")"
fi
command -v starship >/dev/null 2>&1         && eval "$(starship init "$_SHELL_NAME")"

# Starship prompt gates (zsh). The gates read STARSHIP_CMD_STATUS, which
# starship's own precmd (prompt_starship_precmd) computes in place. `add-zsh-hook
# precmd` order is NOT reliable -- devenv/direnv hooks and deja reorder the
# precmd_functions list -- so a separately-registered gate can run BEFORE
# starship's precmd and read a stale status, one prompt behind: on a failed
# command it sets NOALERT (blue cap) while [status] still draws a red ERROR.
#
# Wrap prompt_starship_precmd instead: keep the original and call the gates
# right after it sets the vars. The wrap is applied here (after `starship init`)
# so it is deterministic and immune to later hook reordering. zsh-only; bash
# needs no wrap because starship_precmd sets $? then evals STARSHIP_PROMPT_COMMAND
# before rendering PS1 (that path is registered in bashrc.d/starship-gate.sh).
# Gate definitions live in zshrc.d/starship_prompt.zsh (alert) and
# shell/starship-nix-gate.sh (nix), both sourced before this file. Keep the
# wrap shell-native (no subshell) so it costs no fork per prompt.
#
# Two NESTED ifs, not `[[ ... ]] && (( ... ))`: this file is shared with bash, and
# bash still runs the right-hand side of && as a command. `(( $+functions[x] ))`
# is zsh's function-exists idiom, so under bash it aborts with "arithmetic syntax
# error: operand expected" on every shell start. `(( ))` is ordinary runtime
# syntax for both shells (not a parse error), so nesting leaves it unrun under bash.
if [[ "$_SHELL_NAME" == "zsh" ]]; then
  if (( $+functions[prompt_starship_precmd] )); then
    functions[_starship_precmd_orig]=$functions[prompt_starship_precmd]
    prompt_starship_precmd() {
      _starship_precmd_orig
      _starship_alert_gate
      _starship_nix_gate
    }
  fi
fi
command -v tv >/dev/null 2>&1               && eval "$(tv init "$_SHELL_NAME")"
command -v gh >/dev/null 2>&1               && eval "$(gh completion -s "$_SHELL_NAME")"
command -v gh >/dev/null 2>&1 && gh copilot --version >/dev/null 2>&1 && eval "$(gh copilot alias -- "$_SHELL_NAME")"
command -v uv >/dev/null 2>&1               && eval "$(uv generate-shell-completion "$_SHELL_NAME")"
command -v uvx >/dev/null 2>&1              && eval "$(uvx --generate-shell-completion "$_SHELL_NAME")"
command -v devbox >/dev/null 2>&1           && eval "$(devbox completion "$_SHELL_NAME")"
command -v determinate-nixd >/dev/null 2>&1 && eval "$(determinate-nixd completion "$_SHELL_NAME")"
command -v devenv >/dev/null 2>&1           && eval "$(devenv hook "$_SHELL_NAME")"
command -v tailscale >/dev/null 2>&1        && eval "$(tailscale completion "$_SHELL_NAME")"
command -v wt >/dev/null 2>&1               && eval "$(command wt config shell init "$_SHELL_NAME")"
command -v zmx >/dev/null 2>&1              && eval "$(zmx completions "$_SHELL_NAME")"
command -v rex >/dev/null 2>&1              && eval "$(rex completion "$_SHELL_NAME")"
command -v jj >/dev/null 2>&1               && eval "$(COMPLETE="$_SHELL_NAME" jj)"
command -v thefuck >/dev/null 2>&1          && eval "$(thefuck --alias)"
command -v fzf >/dev/null 2>&1              && eval "$(fzf --$_SHELL_NAME)"

# Dux Shell and Dux Search. Both emit cobra-style completions on the zsh/bash
# `completion` subcommand, the same shape as the entries above. `dsearch` is
# spelled `dsearch` even though its config dir is `danksearch` — see
# nix-config's modules/features/dank-material-shell.nix.
command -v dms >/dev/null 2>&1              && eval "$(dms completion "$_SHELL_NAME")"
command -v dsearch >/dev/null 2>&1          && eval "$(dsearch completion "$_SHELL_NAME")"
