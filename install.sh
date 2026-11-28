DOTFILES_DIR=$(cd "$(dirname "$0")" && pwd)

mkdir -p "$HOME/.config/tmux"
ln -sf "$DOTFILES_DIR/tmux/.tmux.conf" "$HOME/.config/tmux/tmux.conf"

mkdir -p "$HOME/.config"
for name in alacritty kitty nvim labwc fuzzel sfwbar; do
  target="$HOME/.config/$name"
  # keep an existing real folder instead of linking inside it
  if [ -d "$target" ] && [ ! -L "$target" ]; then
    mv "$target" "$target.bak.$(date +%s)"
  fi
  ln -sfn "$DOTFILES_DIR/config/$name" "$target"
done

# fuzzel does not search ~/.icons, so link the Papirus themes where it looks
mkdir -p "$HOME/.local/share/icons"
for theme in Papirus Papirus-Dark; do
  link="$HOME/.local/share/icons/$theme"
  if [ -d "$HOME/.icons/$theme" ] && [ ! -e "$link" ]; then
    ln -sfn "$HOME/.icons/$theme" "$link"
  fi
done

echo "Symlinks created"
