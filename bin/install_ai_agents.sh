#!/bin/bash
set -o pipefail # a pipeline fails when any command in it fails, not only the last one

# install and configure AI coding agents: Claude Code, Codex, Gemini and Copilot.

# native addons that npm builds or downloads in install scripts, newer npm skips scripts that are not listed
npm_allow_scripts=better-sqlite3,onnxruntime-node,koffi,protobufjs,node-pty,@lydell/node-pty,@github/keytar,@google/genai

### Codex, Gemini and Copilot, first so the caveman setup below can use gemini
npm install -g --allow-scripts=$npm_allow_scripts @openai/codex @google/gemini-cli@latest @github/copilot

### Claude Code
# native install (not npm) - drops binary in ~/.local/bin
# plugins are installed from enabledPlugins/extraKnownMarketplaces in development/claude/settings.json
# lavish - standalone skill (not a plugin, so not covered by settings.json)
npx -y skills add kunchenguid/lavish-axi --skill lavish -g -a claude-code -y
curl -fsSL https://claude.ai/install.sh | bash

### Token-reduction tooling
# rtk - Rust Token Killer: CLI proxy that compresses dev command output
# the repo has two packages (rtk, rtk-proxy), so cargo needs the name
cargo install --git https://github.com/rtk-ai/rtk rtk
# rtk writes to CLAUDE_CONFIG_DIR when it is set, the profiles below link RTK.md from ~/.claude
CLAUDE_CONFIG_DIR=~/.claude rtk init -g --auto-patch               # Claude Code hook (non-interactive)
rtk init -g --codex --auto-patch                                   # Codex
rtk init -g --gemini --auto-patch                                  # Gemini
# caveman - token-efficient skills/prompt compression
npm install -g --allow-scripts=$npm_allow_scripts @juliusbrussee/caveman-code
npx -y skills add JuliusBrussee/caveman -a codex                   # Codex
# Gemini, its integrity key goes to an encrypted file, the system keyring can block it for minutes on a new system
if ! gemini extensions list 2>&1 | grep -q caveman; then # the list is printed to stderr
  GEMINI_FORCE_FILE_STORAGE=true gemini extensions install --consent https://github.com/JuliusBrussee/caveman
fi

### Agent workflow
# workmux - git worktrees + tmux windows for running agents in parallel
curl -fsSL https://raw.githubusercontent.com/raine/workmux/main/scripts/install.sh | bash
# zsh completions (oh-my-zsh adds custom/completions to fpath)
mkdir -p ~/.oh-my-zsh/custom/completions
workmux completions zsh > ~/.oh-my-zsh/custom/completions/_workmux
# global config
mkdir -p ~/.config/workmux
ln -sf ~/dotfiles/tmux/workmux/config.yaml ~/.config/workmux/config.yaml
# Claude status hooks come from the workmux-status plugin in development/claude/settings.json

### Claude Code config
# two profiles, picked with CLAUDE_CONFIG_DIR (see claude-work/claude-personal in development/helpers.sh)
# plain ~/.claude is used by `claude` without the alias and gets the work settings
# MCP servers - work only
CLAUDE_CONFIG_DIR=~/.claude-work claude mcp add --scope user --transport http atlassian https://mcp.atlassian.com/v1/mcp
# settings and statusline - linked last so they override anything the installers above patched in
link_claude_profile() {
  local config_dir=$1 profile=$2
  mkdir -p "$config_dir"
  # the private dotfiles-secret repo has its own settings and links them (bin/create_symlinks.sh)
  if [ ! -f ~/dotfiles-secret/claude/"$profile"/settings.json ]; then
    ln -sf ~/dotfiles/development/claude/"$profile"/settings.json "$config_dir"/settings.json
  fi
  ln -sf ~/dotfiles/development/claude/statusline.sh "$config_dir"/statusline.sh
  # rtk init writes global instructions only to ~/.claude, so share them with other profiles
  if [ "$config_dir" != ~/.claude ]; then
    ln -sf ~/.claude/CLAUDE.md "$config_dir"/CLAUDE.md
    ln -sf ~/.claude/RTK.md "$config_dir"/RTK.md
    # editors (claudecode.nvim) write lock files to ~/.claude/ide, so /ide finds them from every profile
    if [ -d "$config_dir"/ide ] && [ ! -L "$config_dir"/ide ]; then
      rm -f "$config_dir"/ide/*.lock
      rmdir "$config_dir"/ide
    fi
    ln -sfn ~/.claude/ide "$config_dir"/ide
  fi
}
link_claude_profile ~/.claude work
link_claude_profile ~/.claude-work work
link_claude_profile ~/.claude-personal personal
