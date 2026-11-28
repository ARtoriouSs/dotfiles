#!/bin/bash
set -o pipefail # a pipeline fails when any command in it fails, not only the last one

# create dir tree
mkdir --parents ~/my_folder/projects/test
mkdir --parents ~/my_folder/other
mkdir --parents ~/my_folder/bin
mkdir --parents ~/my_folder/media/wallpapers

# create global todo file
touch ~/todo.yml

# settings for this computer only, gitignored, sourced by system/environment.sh
if [ ! -f ~/dotfiles/system/locals.sh ]; then
  cat > ~/dotfiles/system/locals.sh <<'LOCALS'
# shellcheck shell=bash
# settings for this computer only, not committed

# monitor for rescale, descale and rescale-default, see `xrandr --listmonitors`
# export MAIN_DISPLAY=DP-0
LOCALS
fi
