#!/bin/bash
set -o pipefail # a pipeline fails when any command in it fails, not only the last one

gh config set git_protocol ssh

### fonts
mkdir --parents ~/.local/share/fonts
curl -fLo ~/.local/share/fonts/DroidSansMNerdFont-Regular.otf https://github.com/ryanoasis/nerd-fonts/raw/HEAD/patched-fonts/DroidSansMono/DroidSansMNerdFont-Regular.otf

fc-cache -f -v # update fonts cache

### terminal profile
if gsettings list-schemas | grep -x org.gnome.Terminal.ProfilesList > /dev/null; then
  terminal_profile=$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")
  profile_path="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$terminal_profile/"

  # nvim status line arrows and icons need a Nerd Font
  gsettings set "$profile_path" use-system-font false
  gsettings set "$profile_path" font 'DroidSansM Nerd Font 12'

  gsettings set "$profile_path" login-shell true
  gsettings set "$profile_path" use-custom-command true
  gsettings set "$profile_path" custom-command 'zsh -l'

  # bigger than any screen, so the window opens maximized
  gsettings set "$profile_path" default-size-columns 400
  gsettings set "$profile_path" default-size-rows 120
fi

### app shortcuts (Cinnamon)
if gsettings list-schemas | grep -x org.cinnamon.desktop.keybindings > /dev/null; then
  add_shortcut() { # id, name, command, binding
    local path="org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/$1/"
    gsettings set "$path" name "$2"
    gsettings set "$path" command "$3"
    gsettings set "$path" binding "['$4']"
  }
  add_shortcut custom0 slack slack '<Primary><Alt>a'
  add_shortcut custom1 telegram telegram-desktop '<Primary><Alt>x'
  add_shortcut custom2 chrome google-chrome '<Primary><Alt>c'
  add_shortcut custom3 Insomnia insomnia '<Primary><Alt>i'
  # shortcuts run without a shell config, so helper functions need their files sourced
  helpers='. ~/dotfiles/system/locals.sh; . ~/dotfiles/system/helpers.sh'
  add_shortcut custom4 rescale "zsh -c '$helpers; rescale'" '<Primary><Alt>k'
  add_shortcut custom5 repeat "zsh -c '$helpers; keyboard-repeat-reset'" '<Primary><Alt>bracketleft'
  gsettings set org.cinnamon.desktop.keybindings custom-list "['custom0', 'custom1', 'custom2', 'custom3', 'custom4', 'custom5']"
fi

### keyboard repeat delay and speed
# stored in dconf, so the desktop settings daemon applies them again after restart,
# wake up and keyboard reconnect, nothing has to run as root or on every boot
for schema in org.cinnamon.desktop.peripherals.keyboard org.gnome.desktop.peripherals.keyboard; do
  if gsettings list-schemas | grep -x "$schema" > /dev/null; then
    gsettings set "$schema" delay 190
    gsettings set "$schema" repeat-interval 23 # ms between repeats, about 43 per second
  fi
done

### Left Alt + Left Shift changes the keyboard layout
# both press orders are bound, '<Alt>Shift_L' alone works only when Alt is pressed first
# right Alt is AltGr in the pl layout, so only the left one works here
# do not add an XKB grp: toggle for the same keys, it switches the layout a second time
for schema in org.cinnamon.desktop.keybindings.wm org.gnome.desktop.wm.keybindings; do
  if gsettings list-schemas | grep -x "$schema" > /dev/null; then
    gsettings set "$schema" switch-input-source "['<Alt>Shift_L', '<Shift>Alt_L', 'XF86Keyboard']"
  fi
done

### Caps Lock as an additional Esc, other keyboard options are kept
for schema in org.cinnamon.desktop.input-sources org.gnome.desktop.input-sources; do
  if gsettings list-schemas | grep -x "$schema" > /dev/null; then
    xkb_options=$(gsettings get "$schema" xkb-options)
    if [[ "$xkb_options" != *"'caps:escape'"* ]]; then
      if [[ "$xkb_options" == *"[]" ]]; then # empty list is printed as "@as []"
        gsettings set "$schema" xkb-options "['caps:escape']"
      else
        gsettings set "$schema" xkb-options "${xkb_options%]}, 'caps:escape']"
      fi
    fi
  fi
done

### display scaling for a big screen, link manually if needed (set MAIN_DISPLAY in system/locals.sh, see `xrandr --listmonitors`):
# mkdir -p ~/.config/autostart && ln -sf ~/dotfiles/system/autostart/scale-up.desktop ~/.config/autostart/scale-up.desktop
# or, for a 5120x2160 monitor on HDMI 2.0 (no 5K at 60 Hz), switch it to 45 Hz and scale in one entry, link only one of the two:
# mkdir -p ~/.config/autostart && ln -sf ~/dotfiles/system/autostart/5k-45hz-scale-up.desktop ~/.config/autostart/5k-45hz-scale-up.desktop
