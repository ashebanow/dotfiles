#!/usr/bin/env just --justfile

# Recipes for working on THIS chezmoi dotfiles repo.
#
# `just` uses the nearest justfile found while searching upward, so being
# inside this repo shadows the global ~/.justfile (installed by chezmoi
# from home/dot_justfile.tmpl). Import it so the global recipes (chezmoi
# update-config, pi-update, nix-config clean/dry-run/switch/build-hm/...)
# stay visible and runnable here too. Recipes defined in THIS file are the
# chezmoi-repo-specific ones; note `build` (chezmoi apply) is the same
# operation as the imported update-config.

import "~/.justfile"

# Build the dotfiles: apply this repo's managed files to the current
# machine (chezmoi apply). Same as update-config, kept under the name you
# reach for when developing this repo.
[group('chezmoi')]
build:
    chezmoi apply

# For testing, make chezmoi forget about script run state
[group('chezmoi')]
clear-chezmoi-script-state:
    chezmoi state delete-bucket --bucket=scriptState

# Re-vendor the Matt Pocock skill set into home/dot_agents/skills from
# mattpocock/skills, refresh the claude/pi symlink trees, and deploy.
#
# The installer has no destination flag (see the script's header for the
# proof), so it cannot write into the chezmoi source directly; the script runs
# it in a throwaway sandbox and copies the result in. Repo-local entries in
# that directory (README.md, linear-cli, afk-loop) are preserved.
#
# Defaults to a dry run; pass `apply` to actually do it. Upstream changes
# arrive as ordinary git diffs -- review them before committing.
[group('agents')]
agents-skills-sync action="stage" *args:
    #!/usr/bin/env bash
    set -euo pipefail
    script="home/private_dot_local/bin/executable_agents-skills-sync"
    case "{{action}}" in
      dry-run|stage|apply) ;;
      *) echo "usage: just agents-skills-sync [dry-run|stage|apply] [-- <options>]" >&2; exit 2 ;;
    esac
    case "{{action}}" in
      dry-run) exec "$script" --dry-run {{args}} ;;
      stage)   exec "$script" --no-apply {{args}} ;;
      apply)   exec "$script" {{args}} ;;
    esac

# ===== SECRET HYGIENE =====

# Refuse to commit a credential into this repo (BOX-212).
#
# The tree is managed, not secret-free: home/dot_pi/agent/private_auth.json is
# tracked so chezmoi creates a 0600 placeholder at ~/.pi/agent/auth.json on a
# fresh machine. The `private_` prefix sets *permissions*; it does nothing to
# keep content out of git, and .gitignore does not cover that path. pi writes
# real credentials into the live file on `/login`, so a `chezmoi add` at the
# wrong moment would copy a key into a tracked file. Real secrets belong in
# BWS, resolved at launch by `secretspec run` (see attribution.sh).
#
# Default checks the staged index — the content about to become a commit.
[group('secrets')]
secrets-guard:
    @home/private_dot_local/bin/executable_secrets-guard

# Same check over every tracked file, not just the index. For a periodic audit
# or CI.
[group('secrets')]
secrets-guard-all:
    @home/private_dot_local/bin/executable_secrets-guard --all
