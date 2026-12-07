#! /bin/zsh

# True iff all arguments are executable in $PATH
function is_bin_in_path {
  if [[ -n $ZSH_VERSION ]]; then
    builtin whence -p "$1" &> /dev/null
  else  # bash:
    builtin type -P "$1" &> /dev/null
  fi
  [[ $? -ne 0 ]] && return 1
  if [[ $# -gt 1 ]]; then
    shift  # We've just checked the first one
    is_bin_in_path "$@"
  fi
}

DOTFILES_BUILD_DIR="$HOME/build/dotfiles/"

autoload colors; colors

function warn_log {
  echo "$fg[yellow]$1$reset_color"
}

function error_log {
  echo "$fg[red]$1$reset_color"
}

function happy_log {
  echo "$fg[green]$1$reset_color"
}

function info_log {
  echo "$fg[blue]$1$reset_color"
}

function backup_and_copy {
  local src="$1"
  local dest="$2"

  if [[ -e "$dest" ]]; then
    local backup="${dest}.old"
    rm -rf "$backup"
    mv "$dest" "$backup"
    info_log "Backed up existing $(basename "$dest") to $backup"
  fi

  mkdir -p "$(dirname "$dest")"
  cp -r "$src" "$dest"
}

# Like backup_and_copy, but links dest to the repo so edits land in git directly.
function backup_and_link {
  local src="$1"
  local dest="$2"

  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    return
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    local backup="${dest}.old"
    rm -rf "$backup"
    mv "$dest" "$backup"
    info_log "Backed up existing $(basename "$dest") to $backup"
  fi

  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
}

while [[ "$#" -gt 0 ]] do 
case $1 in
  --no-neovim) NO_NEOVIM="Y";;
  --no-nvim-rewrite) NO_NVIM_REWRITE="Y";;
  --no-hypr) NO_HYPR="Y";;
  --no-waybar) NO_WAYBAR="Y";;
  --no-term) NO_TERM="Y";;
  --no-opencode) NO_OPENCODE="Y";;
  --no-zed) NO_ZED="Y";;
  --no-rex) NO_REX="Y";;
  *) error_log "Unknown argument passed: $1"
  exit 1;;
esac
shift
done

info_log "Syncing .config files!"

backup_and_copy "$DOTFILES_BUILD_DIR/.scripts" "$HOME/.scripts"

info_log "Synced .scripts folder to $HOME"

# tmux, wezterm
if [[ ! "$NO_TERM" == "Y" ]]; then
  backup_and_copy "$DOTFILES_BUILD_DIR/.tmux.conf" "$HOME/.tmux.conf" || error_log "failure to copy new .tmux.conf"

  backup_and_copy "$DOTFILES_BUILD_DIR/ghostty" "$HOME/.config/ghostty"

  backup_and_copy "$DOTFILES_BUILD_DIR/kitty" "$HOME/.config/kitty"

  backup_and_copy "$DOTFILES_BUILD_DIR/starship.toml" "$HOME/.config/starship.toml"
else
  warn_log "Skipping terminal setup (tmux, wezterm, ghostty, starship)"
fi

# .config'd stuff
if [[ ! "$NO_NEOVIM" == "Y" ]]; then
  backup_and_copy "$DOTFILES_BUILD_DIR/nvim" "$HOME/.config/nvim"
else
  warn_log "Skipping neovim config setup"
fi

if [[ ! "$NO_HYPR" == "Y" ]]; then
  warn_log "No hypr config stuff to setup in this repo right now"
else
  warn_log "Skipping hyprland config setup"
fi

if [[ ! "$NO_OPENCODE" == "Y" ]]; then
  if [[ -d "$DOTFILES_BUILD_DIR/opencode" ]]; then
    backup_and_copy "$DOTFILES_BUILD_DIR/opencode" "$HOME/.config/opencode"
  else
    warn_log "Opencode config not found in repo, skipping install."
  fi
else
  warn_log "Skipping opencode config setup"
fi

if [[ ! "$NO_ZED" == "Y" ]]; then
  if [[ -d "$DOTFILES_BUILD_DIR/zed" ]]; then
    backup_and_copy "$DOTFILES_BUILD_DIR/zed/settings.json" "$HOME/.config/zed/settings.json"
    backup_and_copy "$DOTFILES_BUILD_DIR/zed/keymap.json" "$HOME/.config/zed/keymap.json"
  else
    warn_log "Zed config not found in repo, skipping install."
  fi
else
  warn_log "Skipping zed config setup"
fi

if [[ ! "$NO_REX" == "Y" ]]; then
  if [[ -d "$DOTFILES_BUILD_DIR/rex" ]]; then
    backup_and_link "$DOTFILES_BUILD_DIR/rex" "$HOME/.config/rex"
  else
    warn_log "Rex config not found in repo, skipping install."
  fi
else
  warn_log "Skipping rex config setup"
fi

happy_log "Finished install!"
