# system
alias dog="cat" # the most important one
alias ccat="pygmentize -g -O style='colorful'" # colored cat
alias e="echo"
alias c="cd .."
alias k9="kill -9"
alias upd="sudo apt update --yes"
alias upg="sudo apt upgrade --yes"
alias install="sudo apt --yes update; sudo apt --yes install"
alias todo="$VISUAL $TODO"
alias todol="$VISUAL todo.yml" # local todo
alias v=$VISUAL
alias path='echo $PATH'

alias susp="systemctl suspend"
alias shut="systemctl poweroff"
alias halt="systemctl poweroff"

alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# dotfiles quick access
alias cdd="cd ~/dotfiles"
alias zprofile="$VISUAL ~/dotfiles/system/.zprofile"
alias zshrc="$VISUAL ~/dotfiles/system/.zshrc"
alias envs="$VISUAL ~/dotfiles/system/environment.sh"
alias locals="$VISUAL ~/dotfiles/system/locals.sh"
alias gitconfig="$VISUAL ~/dotfiles/git/.gitconfig"
alias gitignore-global="$VISUAL ~/dotfiles/git/.gitignore.global"
alias cdf="cd ~/frogswamp" # https://github.com/ARtoriouSs/frogswamp

# system files access
alias hosts="sudoedit /etc/hosts"
alias pg-hba="sudoedit /etc/postgresql/*/main/pg_hba.conf"

# some russian layout equivalents for wrong keyboard layout
alias "с"="cd .."
alias "св"="cd"

# some caps equivalents
alias "C"="c"
alias "CD"="cd"

# handy grep aliases from default .bashrc
if [ -x /usr/bin/dircolors ]; then
  alias grep="`which grep` --color=auto"
  alias fgrep="`which fgrep` --color=auto"
  alias egrep="`which egrep` --color=auto"
fi

# ls
alias ls='ls --color=auto -h'
alias la='ls -A'
alias l="la"
alias ll='ls -alh --color=auto --group-directories-first'

reload() {
  source ~/.zprofile
  source ~/.zshrc
}

# open with default application
o() {
  [ -z "$1" ] && xdg-open . || xdg-open $@
}

# display linux 256 colors
color-list() {
  for i in {0..255}; do
    printf "\x1b[38;5;${i}mcolor%-5i\x1b[0m" $i
    if ! (( ($i + 1) % 8 )); then
      echo
    fi
  done
}

# cd to $PROJECTS, single quotes so $CURRENT_PROJECT is read on every call
# (private_settings.sh from dotfiles-secret that sets it is sourced after this file)
alias cdcc='cdp $CURRENT_PROJECT/..' # if project is in subdirectory
alias cdc='cdp $CURRENT_PROJECT'
alias cdt="cdp test"

# current project copies: cd0 is the project itself, cd1/cd2 are "-1"/"-2" postfixed ones
alias cd0="cdc"
alias cd1='cdp $CURRENT_PROJECT-1'
alias cd2='cdp $CURRENT_PROJECT-2'

cdp() {
  cd $PROJECTS/$1
}

# clean $PROJECTS/test directory
clean-test() {
  rm -rf $PROJECTS/test
  mkdir $PROJECTS/test
  cd $PROJECTS/test
  git init > /dev/null
  cd - > /dev/null
}

# copy to system clipboard
clip() {
  xclip -rmlastnl -selection clipboard $1
}

make-free-space() {
  sudo apt autoremove --purge # remove unused packages
  sudo flatpak repair # remove unused objects in /var/lib/flatpack/repo/objects
  sudo journalctl --vacuum-size=200M # keep only the newest 200 MB of logs
}

# show weather
wttr() {
  local url="wttr.in?FMp"

  case "$1" in
    1) url+='1' ;;
    2) url+='2' ;;
    3) ;;
    *) url+='0' ;;
  esac

  curl $url
}

proxy-up() {
  export http_proxy=$HTTP_PROXY_SERVER
  export https_proxy=$HTTPS_PROXY_SERVER
  export HTTP_PROXY=$HTTP_PROXY_SERVER
  export HTTPS_PROXY=$HTTPS_PROXY_SERVER
}

proxy-down() {
  unset http_proxy
  unset HTTP_PROXY
  unset https_proxy
  unset HTTPS_PROXY
}

# Rescale the specified monitor for big screens (Mint allows to scale 200+% only)
# the monitor is the first argument, then MAIN_DISPLAY from system/locals.sh, then DP-0
# https://askubuntu.com/questions/1029436/enable-fractional-scaling-for-ubuntu-18-04
# https://askubuntu.com/a/1056366/1113014
# xrandr --listmonitors to see the available displays
rescale() {
  xrandr --output "${1:-${MAIN_DISPLAY:-DP-0}}" "${@:2}" --scale 1.5x1.5
}

descale() {
  xrandr --output "${1:-${MAIN_DISPLAY:-DP-0}}" "${@:2}" --scale 0.8x0.8
}

# Reset scaling to default
rescale-default() {
  xrandr --output "${1:-${MAIN_DISPLAY:-DP-0}}" "${@:2}" --scale 1x1
}

# Decrease keyboard repeat delay and increase speed
alias repeat="keyboard-repeat-reset"
keyboard-repeat-reset() {
  local schema
  for schema in org.cinnamon.desktop.peripherals.keyboard org.gnome.desktop.peripherals.keyboard; do
    if gsettings list-schemas | grep -qx "$schema"; then
      gsettings set "$schema" delay 190
      gsettings set "$schema" repeat-interval 23
    fi
  done
  xset r rate 190 43
}

futbik() {
  docker run -t -p 6878:6878 ghcr.io/martinbjeldbak/acestream-http-proxy &
  google-chrome \
    "http://127.0.0.1:6878/ace/manifest.m3u8?id=lower" \
    "http://127.0.0.1:6878/ace/getstream?id=higher" \
    "https://search-ace.stream/"
}
