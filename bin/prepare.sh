#!/bin/bash
set -o pipefail # a pipeline fails when any command in it fails, not only the last one

# this script should prepare a recently installed system to use

cd ~/dotfiles/bin # if ran from outside

./clone_secret.sh # first, because it asks for the GitHub password
./create_dir_tree.sh
./install_cli.sh
./install_gui.sh
./configure_system.sh
./install_rbenv.sh
./install_zsh.sh && source ~/.zprofile
./install_vim.sh
./install_ai_agents.sh
./create_symlinks.sh

sudo apt update
sudo apt --fix-broken install --yes
sudo apt clean

git remote set-url origin git@github.com:$GITHUB_USERNAME/dotfiles.git # change remote link for this repo to use SSH
git config core.hooksPath .githooks # gitleaks pre-commit hook, git doesn't take hooks from a cloned repo by itself

cd -

# reminder about manual/GUI configurations
echo
echo "Now you may need to perform some manual configuration:"
echo
echo "1) Reboot"
echo "2) Enable fractional scaling in GNOME on start up (if running on a huge screen):"
echo 'Settings -> Startup Applications -> Add `xrandr --output DP-4 --scale 1.5x1.5` (replace DP-4 with your monitor listed in `xrandr --listmonitors`)'
echo 'Or set MAIN_DISPLAY in dotfiles/system/locals.sh and link dotfiles/system/autostart/scale-up.desktop to ~/.config/autostart (see configure_system.sh)'
echo 'For a 5120x2160 monitor on HDMI 2.0 link dotfiles/system/autostart/5k-45hz-scale-up.desktop instead, it also switches the monitor to 45 Hz'
echo "3) Bind rescale() and repeat() functions to shortcuts in Settings -> Keyboard -> Keyboard Shortcuts -> Custom Shortcuts (use original commands, not functions themselves)"
echo "Newer Mint should have it in settings - Settings -> Display -> Settings -> Enable Fractional Scaling (experimental)"
echo "4) Reboot again :)"
echo "5) Copy the main SSH key (or create a new one with add_ssh.sh, add it to GitHub)"
echo "6) Optionally set up frogswamp home server management:"
echo "Copy the frogswamp SSH key to ~/.ssh/frogswamp_ed25519 (and .pub) and the age key to ~/.config/sops/age/keys.txt,"
echo "then run bootstrap_frogswamp.sh"
echo "Without the keys the script generates new ones, you can still replace them with the old ones after it finishes"
echo
echo "Also you can manually run enable_snap.sh when needed."
echo "Run secret-decrypt after bootstrap_frogswamp.sh puts the age key in place."
echo "Run auth.sh to log in to gh, glab, Copilot, Claude Code, Atlassian MCP, Codex and Gemini, it asks before each one."
echo

# show what is still missing, in a zsh login shell so the new environment and rc file are loaded
echo "Healthcheck:"
zsh -lic ~/dotfiles/bin/healthcheck.sh

exec zsh -l # relogin in the end
