# dotfiles

Personal config for a Debian laptop running the [labwc](https://labwc.github.io/)
Wayland compositor. The desktop is meant for focused work: a quiet grey bar,
a launcher and a shortcut overlay that take focus only while open.

| Path | What it configures |
|---|---|
| `config/labwc/` | compositor: keybindings, autostart, per-machine settings, shortcut overlay |
| `config/sfwbar/` | top bar and its popups: volume, power, session, Wi-Fi, Bluetooth, notifications |
| `config/fuzzel/` | application launcher |
| `config/kitty/` | terminal; each window starts its own tmux session |
| `config/nvim/` | Neovim with lazy.nvim |
| `tmux/.tmux.conf` | tmux, linked to `~/.config/tmux/tmux.conf` |
| `config/libinput-gestures.conf` | touchpad gestures: three-finger swipe switches workspace |

## Install

Install the dependencies below, then:

```sh
git clone <this repo> ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` links each folder into `~/.config`. A real folder already there
is moved to `<name>.bak.<timestamp>` first. It also clones the tmux plugin
manager and warns about programs it cannot find. Run it again at any time.

Afterwards:

- Start tmux and press `prefix + I` to install its plugins.
- Open Neovim once; lazy.nvim and mason install plugins and language servers.
- Log in to labwc again so `autostart` runs; it also starts the gesture daemon.

## Dependencies

- Desktop: `labwc sfwbar fuzzel swayidle gtklock playerctl pavucontrol
  wlr-randr grim slurp swappy`
- Shortcut overlay: `python3-gi gir1.2-gtklayershell-0.1`
- Touchpad gestures: `wtype` (from apt) and `libinput-gestures` (not in Debian;
  install it from its upstream project). Your user must be in the `input` group.
- Terminal and editor: `kitty tmux nvim ripgrep` (and a C compiler, for the
  treesitter parsers)
- Fonts and icons: Noto Sans, JetBrainsMono Nerd Font, Papirus icons

## Keys

| Key | Action |
|---|---|
| Super+Return | terminal |
| Super+D | launcher |
| Super+/ | list all shortcuts |
| Print | screenshot a region, then annotate it |
| Super+1 … 4 | go to workspace 1 … 4 |
| Super+Alt+1 … 4 | move the focused window to workspace 1 … 4 |
| Ctrl+Alt+Left / Right | previous / next workspace |
| Three-finger swipe left / right | next / previous workspace |

## Per-machine settings

Settings for one computer go in `config/labwc/hosts/<hostname>.sh`, named after
`uname -n`. `autostart` sources it if it exists.

`AGENTS.md` has more detail on conventions and how to check changes.
