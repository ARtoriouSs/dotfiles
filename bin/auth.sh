#!/bin/bash
set -o pipefail # a pipeline fails when any command in it fails, not only the last one

# logs in to every tool that needs an account, asks before each one, safe to re-run

ask() {
  local answer
  while true; do
    read -r -p "$1 [y/n] " answer < /dev/tty
    case $answer in
      [Yy]*) return 0 ;;
      [Nn]*) return 1 ;;
    esac
  done
}

ask "Log in to GitLab (glab)?" && glab auth login
ask "Log in to GitHub (gh)?" && gh auth login
# :Copilot setup shows a device code and opens the browser, quit nvim when it's done
ask "Log in to GitHub Copilot in nvim?" && nvim -c 'Copilot setup'
ask "Log in to Claude Code, personal profile?" && CLAUDE_CONFIG_DIR=~/.claude-personal claude auth login
ask "Log in to Claude Code, work profile?" && CLAUDE_CONFIG_DIR=~/.claude-work claude auth login
# MCP OAuth can be done only inside a session
if ask "Log in to the Atlassian MCP in the work Claude profile?"; then
  echo "Run /mcp, pick atlassian and authenticate, then quit with /exit"
  CLAUDE_CONFIG_DIR=~/.claude-work claude
fi
ask "Log in to Copilot CLI?" && copilot login
ask "Log in to Codex?" && codex login
# gemini has no login command, it asks for the auth method on the first start, quit with /quit after it
ask "Log in to Gemini?" && gemini
