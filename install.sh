#!/bin/sh
# Link the dotfiles into $HOME. Safe to run again.
set -eu

DOTFILES_DIR=$(cd "$(dirname "$0")" && pwd)

# link <source> <target>: point target at source. A real file or folder
# already at target is moved aside instead of being linked into or replaced.
link() {
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    backup="$2.bak.$(date +%s)"
    mv "$2" "$backup"
    echo "Moved $2 to $backup"
  fi
  ln -sfn "$1" "$2"
}

mkdir -p "$HOME/.config/tmux"
link "$DOTFILES_DIR/tmux/.tmux.conf" "$HOME/.config/tmux/tmux.conf"

for name in kitty nvim labwc fuzzel sfwbar; do
  link "$DOTFILES_DIR/config/$name" "$HOME/.config/$name"
done
link "$DOTFILES_DIR/config/libinput-gestures.conf" \
  "$HOME/.config/libinput-gestures.conf"

# fuzzel does not search ~/.icons, so link the Papirus themes where it looks
mkdir -p "$HOME/.local/share/icons"
for theme in Papirus Papirus-Dark; do
  link_path="$HOME/.local/share/icons/$theme"
  if [ -d "$HOME/.icons/$theme" ] && [ ! -e "$link_path" ]; then
    ln -sfn "$HOME/.icons/$theme" "$link_path"
  fi
done

# tmux plugin manager; tmux.conf fails on start without it
tpm="$HOME/.config/tmux/plugins/tpm"
if [ ! -d "$tpm" ]; then
  if command -v git >/dev/null 2>&1 &&
    git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm"; then
    echo "Installed tpm; press prefix + I in tmux to install the plugins"
  else
    echo "warning: could not install tpm; clone tmux-plugins/tpm into $tpm" >&2
  fi
fi

# programs the config relies on; only a warning, they may live elsewhere
missing=""
for cmd in labwc sfwbar fuzzel kitty tmux nvim swayidle gtklock playerctl \
  pavucontrol wlr-randr grim slurp swappy python3 libinput-gestures wtype; do
  command -v "$cmd" >/dev/null 2>&1 || missing="$missing $cmd"
done
[ -z "$missing" ] || echo "warning: not found in PATH:$missing" >&2

echo "Done"
