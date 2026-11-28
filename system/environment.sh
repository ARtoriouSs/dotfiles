# shellcheck shell=bash
export N_PREFIX=$HOME/.n # node versions from n, see bin/install_cli.sh
export PATH=$HOME/bin:/usr/local/bin:$HOME/.local/bin:$N_PREFIX/bin:$HOME/.rbenv/bin:/usr/games:$PATH
export PATH=$HOME/.rbenv/bin:$PATH # rbenv
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/:$PATH" # asdf executable
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH" # asdf shims
export PATH=.git/safe/../../bin:$PATH # git-safe
export PATH=$HOME/my_folder/bin/diff-so-fancy:$PATH # diff-so-fancy

# variables
export DOTFILES_VIM=~/dotfiles/vim/ # dotfiles vim configuration location
export VISUAL=nvim
export EDITOR=ex
export GREP_TOOL=rg
export BUNDLE_JOBS=3 # parallel gem installs, ~/.bundle/config keeps private gem server settings
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01' # colored GCC warnings and errors
# use 256 colors only when the terminal reports plain xterm, tmux sets its own TERM
[ -z "$TMUX" ] && [ "$TERM" = "xterm" ] && export TERM=xterm-256color

# fuzzy search
export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'

# logins
export GITHUB_USERNAME=ARtoriouSs
export GITLAB_USERNAME=ARtoriouS
export BITBACKET_USERNAME=ARtoriouS

# directories and files access
export MY_FOLDER=~/my_folder
export PROJECTS=~/my_folder/projects
export TODO=~/todo.yml

### initializations

# dircolors
if [ -x /usr/bin/dircolors ]; then
  test -r $HOME/.dircolors && eval "$(dircolors -b $HOME/.dircolors)" || eval "$(dircolors -b)"
fi

eval "$(rbenv init -)" # rbenv

export KIEX_HOME="$HOME/.kiex" # used inside "$KIEX_HOME/scripts/kiex", so needs to be set
test -s "$KIEX_HOME/scripts/kiex"  && source "$KIEX_HOME/scripts/kiex" # kiex
test -s "$HOME/.cargo/env"         && source "$HOME/.cargo/env"        # cargo

# settings for this computer only (bin/create_dir_tree.sh creates it), last so it can override anything above
test -s "$HOME/dotfiles/system/locals.sh" && source "$HOME/dotfiles/system/locals.sh"
