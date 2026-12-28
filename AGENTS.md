# AGENTS.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a chezmoi-managed dotfiles repository targeting multiple platforms, with primary focus on Bluefin-DX/Bazzite systems. The repository uses a template-driven approach for cross-platform configuration management.

## Key Architecture

### Directory Structure

- `home/` - All dotfiles and configuration templates (chezmoi target root)
- `lib/install/` - Installation scripts (manual-only; not run automatically by chezmoi)
- `lib/common/` - Shared shell functions (platform detection, logging, etc.) used by `lib/install/`

### Platform Support

The system detects and configures for:

- **Linux**: Arch-based (primary), Debian/Ubuntu, Fedora-based immutable
- **macOS**: Darwin platform
- **Windows**: WSL2 environment
- **Containers**: Distrobox integration

### Template System

Uses chezmoi's templating with platform detection:

- `.chezmoi.toml.tmpl` - Main configuration template
- Feature flag: `headless` (machines with no screen/keyboard get minimal config; see `CONTEXT.md`)
- Platform variables: `arch`, `debian`, `fedora`, `darwin`

## Development Commands

### Chezmoi Operations

```bash
# Apply all changes
chezmoi apply

# Dry run to see what would change
chezmoi diff

# Add new files to chezmoi
chezmoi add ~/.config/newfile

# Edit templates
chezmoi edit ~/.bashrc

# Re-run install script
chezmoi init --apply https://github.com/ashebanow/dotfiles.git
```

### Installation System

Package installation is manual — chezmoi apply no longer triggers it automatically.

```bash
# Run the manual installers (macOS Xcode residue + Bitwarden services)
./install.sh
```

## Installation Script Architecture

### Core Scripts (`lib/install/`)

- `main.sh` - entrypoint called by `install.sh`. Runs the other scripts in this directory in order.
- `prerequisites.sh` - basic system preparation. On the nix-managed hosts (nix-darwin macOS, NixOS servers) all CLI tools come from the nix flake (`modules/features/cli-*.nix` in the lumquat nix-config), so this only fills non-nix Linux gaps and macOS Xcode/Command Line Tools.
- `bitwarden_services.sh` - Bitwarden session management (launchd/systemd/shell fallback)

### Shared Utilities (`lib/common/`)

- `all.sh` - sources the rest of `lib/common/` (platform detection, logging)
- `logging.sh`, `system_environment.sh`

This repo contains **no package-installation mechanism**. Package installation
is owned by nix (nix-darwin on macOS, NixOS on servers, nix on non-NixOS Linux),
as are Homebrew casks on macOS. `prerequisites.sh` only handles the macOS
residue nix cannot supply (Xcode + Command Line Tools).

All install scripts source `lib/common/all.sh` and should use its logging/helper functions.

## Configuration Areas

### Development Environment

- **Zed**: Modern editor config in `home/dot_config/zed/`
- **Neovim**: Lua-based config in `home/dot_config/nvim/`
- **VS Code**: JSON configs with templating in `home/dot_config/Code/User/`

### Shell Environment

- **Fish/Zsh**: Configs with shared aliases and functions
- **Starship**: Cross-shell prompt configuration
- **CLI tools**: bat, eza, fzf, ripgrep with consistent theming

### Desktop (Linux)

- **Hyprland**: Preferred Window Manager.
- **Niri**: An alternatve Window Manager.
- **Gnome**: Development Environment preinstalled on many distros. Kept as a fallback in case
  Hyprland or Niri breaks.
- **Waybar**: Status bar for Niri and Hyprland.
- **Font management**: Nerd Fonts installation and configuration, using `getnf`.

## Secrets Management

Uses Bitwarden CLI integration for sensitive data:

- SSH keys and Git credentials
- API tokens and personal information
- Template functions: `bitwarden`, `bitwardenFields`

Never commit secrets directly - always use chezmoi templating with Bitwarden.

## Testing Installation Changes

TODO: All mini-scripts like this should really be in a Justfile.

1. Test platform detection:

   ```bash
   source lib/common/all.sh
   echo "Platform: $PLATFORM, Distro: $DISTRO"
   ```

2. Use distrobox for testing different environments:

   ```bash
   distrobox create --name test-arch --image archlinux:latest
   distrobox enter test-arch
   ```

3. Dry-run chezmoi changes:
   ```bash
   chezmoi diff
   ```

## Common Patterns

### Template Modifications

1. Edit source files with `chezmoi edit`
2. Use `chezmoi diff` to preview changes
3. Apply with `chezmoi apply`

### Platform-Specific Configuration

Use chezmoi conditionals in templates:

```
{{- if eq .chezmoi.os "darwin" }}
# macOS specific config
{{- else if .debian }}
# Debian specific config
{{- end }}
```

### Editable Client Configs (symlink pattern)

Apps that rewrite their own config file (Claude Code, pi, Zed, VS Code) are not
managed as ordinary chezmoi targets: chezmoi would read the app's rewrite as a
user edit and stop to ask, and `apply --force` would discard it. Instead the
config lives in the source tree as a git-tracked `editable-<name>.json` file —
ignored by chezmoi via a `.chezmoiignore` in the same directory — and the target
is a symlink to it:

```
home/dot_claude/editable-settings.json        # the real file, tracked in git
home/dot_claude/.chezmoiignore                # contains: editable-settings.json
home/dot_claude/symlink_settings.json.tmpl    # {{ .chezmoi.sourceDir }}/dot_claude/editable-settings.json
```

The app's edits then land in the tracked file and appear as a git diff. Used for
`~/.claude/settings.json`, `~/.pi/agent/{settings,models,trust}.json`,
`~/.config/zed/{settings,keymap}.json`, `~/.config/zennotes/config.toml`, and VS
Code's `settings.json` and `keybindings.json`.

The app must write *through* a symlink; one that renames a temp file over its
config replaces the link with a regular file.

### Desktop-Themed Configs (Linux)

Noctalia rewrites the theme setting inside app configs. Do not use the symlink
pattern for these: the generated theme would land in the tracked file and reach
the Macs. Template the theme setting instead, so that it already matches what
Noctalia's hook would write when its theme file exists, and falls back to gruvbox
everywhere else. See `btop.conf.tmpl`, `cava/config.tmpl`, `ghostty/config.tmpl`
and `lazygit/config.yml.tmpl`. The generated theme files are never tracked.

## Branch Strategy

- `main` - Stable configuration
- `gum` - Current development branch
- Feature branches for major changes

Always test changes on development systems before merging to main.

## Agent skills

### Issue tracker

Issues for this repo live in Linear — team Boxbow, project Chezmoi — reached through the
`linear` CLI (never an MCP). GitHub is code-only. See `docs/agents/issue-tracker.md`.

### Triage labels

Boxbow has no labels for four of the five canonical triage roles.
Triage shows up as a category label (`Feature` / `Bug` /
`Improvement`) plus the `Ready For Agent` and `Deferred`
labels; the remaining roles resolve to Linear workflow states
or a comment. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `CONTEXT.md` at the repo root plus `docs/adr/`. See `docs/agents/domain.md`.

## Delegation

Use the `subagent` tool for work that is independent of the current conversation:

- Broad read-only research or code surveys →
  `access: "read"`, `background: true`.
- Reviews or diagnostics that need a shell but must not
  edit → `access: "inspect"`.
- Parallel implementation → `access: "write"`, one child per
  worktree (pass `cwd`); never two writers in one checkout.

Give each child a complete, self-contained task (it can't see this
conversation) and ask for a short final report, with bulk output
written to a file.

The policy is worth adding mainly for access. Pi picks it, and the
default is write. Telling Pi to use read or inspect for research and
reviews is what gets you the security benefits I described earlier.
