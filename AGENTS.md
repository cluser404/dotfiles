# Context for coding agents

Personal dotfiles for a Linux (Debian) laptop running the `labwc` Wayland
compositor.

## Design principle

The desktop is for focused work.

- The bar must not draw attention from the main content: neither ugly nor
  flashy, only enough for day-to-day use. Group related controls behind one
  icon instead of adding icons.
- Things opened on demand (launcher, shortcut overlay) should clearly have
  focus while they are open.

## Layout

`~/.config/<name>` is a symlink to `config/<name>` here, so editing a file in
either place changes the live setup.

| Path | Purpose |
|---|---|
| `config/labwc/` | compositor: `rc.xml`, `autostart`, `hosts/`, `scripts/` |
| `config/sfwbar/` | top bar: `sfwbar.config` and local widgets |
| `config/fuzzel/` | application launcher (Super+D) |
| `config/kitty/` | terminal (Super+Return) |
| `config/alacritty/` | second terminal; starts tmux session `main` |
| `config/nvim/` | Neovim, plugins managed by lazy.nvim |
| `tmux/.tmux.conf` | linked to `~/.config/tmux/tmux.conf` |
| `install.sh` | creates all the links |

When adding a config, add its link to `install.sh` and a row here.

## Conventions

- **Palette** (greys, no bright accent), defined at the top of the CSS section
  in `sfwbar.config`: background `#1c1d21`, text `#b8bac1`, muted accent
  `#7d8799`, border `#2c2e34`. Font: Noto Sans. Icons: Papirus-Dark. The
  values are copied into `fuzzel.ini` and `labwc/scripts/keybinds.py`, so
  change them together.
- **Machine-specific settings** go in `config/labwc/hosts/<uname -n>.sh`, not
  in `autostart`.
- **Keybindings** live in `labwc/rc.xml`. The Super+/ overlay reads that file.
  Its list of built-in `labwc` defaults is hard-coded in `keybinds.py`.

## sfwbar notes

- Config uses `#Api2`. Documentation: `man sfwbar`; stock widgets are in
  `/usr/local/share/sfwbar/`.
- `power.widget` (battery, brightness, keep-awake, power profile) replaces the
  stock battery, backlight, idle inhibitor and upower widgets. The idle
  inhibitor must stay attached to the visible bar button, not the popup.
- `min_brightness` is also applied at startup.
- Scanner values need a `$` prefix to be read as text (`$MprisTitle`).

## Gotchas

- fuzzel reads `~/.config/fuzzel/fuzzel.ini`, and does not find themes in
  `~/.icons`; `install.sh` links Papirus into `~/.local/share/icons`.
- `keybinds.py` uses `/usr/bin/python3` with GTK 3 and gtk-layer-shell, and
  must pin the `Gdk` version to 3.0.
- Some paths are hard-coded to `/home/cluser` (`labwc/rc.xml`,
  `alacritty.toml`, `nvim/lua/config/clangdsetup.lua`).
- tmux plugins are not in the repo; clone `tpm` into
  `~/.config/tmux/plugins/tpm`.

## Dependencies

`labwc sfwbar fuzzel kitty alacritty tmux nvim swayidle gtklock playerctl
pavucontrol wlr-randr python3-gi gir1.2-gtklayershell-0.1`, Noto Sans,
JetBrainsMono Nerd Font, Papirus icons.

## Checking changes

- `sh -n install.sh`; test it with `HOME=<empty temp dir> sh install.sh`.
- `fuzzel --check-config`
- `~/.config/labwc/scripts/keybinds.py --print`
- `labwc --reconfigure` reloads `rc.xml`; `autostart` runs only at login.
- Restart the bar: `pkill -x sfwbar; sfwbar > /dev/null 2>&1 &`
- To preview visuals without touching the live session, run a headless
  `labwc` (`WLR_BACKENDS=headless`) with its own `XDG_RUNTIME_DIR` and capture
  it with `grim`. Hardware widgets there still act on the real machine.

## Git

Commit or push only when asked. Never add secrets; the repo is pushed to
GitHub.
