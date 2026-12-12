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
| `config/kitty/` | terminal (Super+Return); `tmux-start.sh` gives each window its own tmux session |
| `config/nvim/` | Neovim, plugins managed by lazy.nvim |
| `tmux/.tmux.conf` | linked to `~/.config/tmux/tmux.conf` |
| `config/libinput-gestures.conf` | touchpad gestures (3-finger swipe = workspace); `autostart` starts `libinput-gestures`; keys are sent with `wtype` |
| `install.sh` | creates all the links, clones `tpm`, warns about missing programs |
| `README.md` | install steps for people; this file is for agents |

When adding a config, add its link to `install.sh` and a row here and in
`README.md`.

## Conventions

- **Palette** (greys, no bright accent), defined at the top of the CSS section
  in `sfwbar.config`: background `#1c1d21`, text `#b8bac1`, muted accent
  `#7d8799`, border `#2c2e34`. Font: Noto Sans. Icons: Papirus-Dark. The
  values are copied into `fuzzel.ini` and `labwc/scripts/keybinds.py`, so
  change them together.
- **Workspaces:** four, set in `<desktops>` in `labwc/rc.xml`. Their names
  (`1`..`4`) must match the `pins` of the pager in `sfwbar.config`, or the
  pager shows the wrong labels. labwc has no default workspace keys; ours are
  in `rc.xml` and listed in their own section of the overlay.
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
- `volume.widget` replaces the stock volume widget and its popup (speaker
  button; popup with volume, output device and a mixer link). `next-sink.sh`
  switches the default output and skips unplugged HDMI sinks.
- A widget file places only one `export`ed element in the bar.
- `bluez-popup.widget` and `wifi.widget` are local copies of the stock files
  of the same name; sfwbar loads them in place of the stock ones. They are
  restyled to match `power.widget` and `volume.widget`. When sfwbar is
  upgraded, compare them with `/usr/local/share/sfwbar/`.
- `session.widget` (power icon menu) replaces the stock one: Lock, Suspend and
  Hibernate run at once, and only the titles in its `session_confirm` list
  (Logout, Reboot, Shutdown) ask first. Its icon names in `sfwbar.config` are
  base names; the widget adds `-symbolic`.
- Bar icons are solid glyphs of one size: the Papirus symbolic set, except
  the Wi-Fi signal icon in `network.widget`. That one is an SVG drawn as four
  solid segments that dim with signal strength, because the symbolic Wi-Fi
  icons barely differ between strong and medium. The stock custom SVGs for
  Wi-Fi and the bell were thin outlines and looked out of place; the bell in
  `ncenter.widget` is now the symbolic `notification(-new)` icon. SVG colours
  resolve only `@theme_fg_color` and `@theme_bg_color`.
- `ncenter.widget` is a local copy of the stock notification centre too.
  sfwbar itself is the notification daemon (it owns
  `org.freedesktop.Notifications`). To preview it, give the headless session
  a private bus (`dbus-daemon --session --fork --print-address`), or the real
  bar receives the test notifications; send them with `gdbus call ... Notify`.
- `bluez-popup.widget` scrolls its list (`vscroll`); the list height comes
  from `min-height` on the popup frame plus `vexpand` on the scroller. Put the
  height on the list, or use `-GtkWidget-max-height`, and the list collapses.
  Touchpad scrolling did not work in the Wi-Fi list, so `wifi.widget` has no
  scroll area and the popup grows to fit; it hides unknown networks below 30%.
- sfwbar divides whole numbers as integers: `Volume("sink-volume")/100` is 0.
  Multiply by `0.01`.
- A headless session cannot open popups (no pointer). To preview one, copy
  the config, make the popup's contents the exported `grid` (inline any
  included file, since an export inside an include is ignored; keep
  scrolling on, or a collapsed list goes unnoticed), and give the
  session `PULSE_SERVER=unix:/run/user/$UID/pulse/native`. Start `labwc` with
  `-C <empty dir>`, or it runs the real `autostart`.

## Gotchas

- fuzzel reads `~/.config/fuzzel/fuzzel.ini`, and does not find themes in
  `~/.icons`; `install.sh` links Papirus into `~/.local/share/icons`.
- `keybinds.py` uses `/usr/bin/python3` with GTK 3 and gtk-layer-shell, and
  must pin the `Gdk` version to 3.0.
- Touchpad gestures: `libinput-gestures` is a Python daemon, installed by hand
  from its upstream project (no Debian package), that reads the touchpad and
  runs the commands in `config/libinput-gestures.conf`. Those commands press
  the workspace keys from `rc.xml` with `wtype`, which labwc treats as real
  key presses. `autostart` starts the daemon at login; `labwc --reconfigure`
  does not restart it. Its process name is `python3`, so find it with
  `pgrep -f libinput-gestures`, not `pgrep -x`.
- tmux plugins are not in the repo. `install.sh` clones `tpm` into
  `~/.config/tmux/plugins/tpm`; `prefix + I` installs the plugins.
- Each kitty window runs its own tmux session, which ends when the window
  closes (`destroy-unattached`). tmux-resurrect only helps if saved by hand
  (`prefix + Ctrl-s`). tmuxinator is installed separately and not in the repo.
- **nvim**: Neovim is a 0.12 nightly. Style: tabs in Lua (`.editorconfig`).
  - General keys are in `lua/config/keymaps.lua`; a plugin's own keys live in
    its spec under `lua/plugins/`. Format is `<leader>cf`, because
    `<leader>f` is the prefix of the Telescope and neo-tree keys. Tab and
    Shift-Tab switch buffers on purpose (this costs Ctrl-I jump-forward).
  - Completion capabilities are set for all language servers with
    `vim.lsp.config("*", ...)` in `plugins/cmp.lua`. Snippets are Neovim's
    own (`vim.snippet`), not a plugin.
  - Language servers come from mason-lspconfig, which installs and enables
    them; `config/vuesetup.lua` and `config/clangdsetup.lua` only configure
    two of them. Non-server tools (prettier, tree-sitter-cli) are installed
    by mason in `plugins/mason-lspconfig.lua`. `lua/config/lspsetup.lua` turns
    on inline diagnostics and `gd` / `gD`.
  - nvim-treesitter is on its `main` branch (the old `master` is archived).
    It builds parsers with the `tree-sitter` CLI and a C compiler, into
    `~/.local/share/nvim/site`, and Neovim itself does the highlighting
    (started from a `FileType` autocmd in `plugins/treesitter.lua`).
  - Telescope live grep needs `ripgrep` (apt), which is not a mason package.
  - `vim.fn.expand()` on a path with a wildcard returns every match; do not
    use it to build a glob for clangd (`clangdsetup.lua` uses `os_homedir`).

## Dependencies

`labwc sfwbar fuzzel kitty tmux nvim ripgrep swayidle gtklock playerctl
pavucontrol wlr-randr python3-gi gir1.2-gtklayershell-0.1 grim slurp swappy pactl
libinput-gestures wtype`,
Noto Sans, JetBrainsMono Nerd Font, Papirus icons. `install.sh` warns about
any that are missing. `libinput-gestures` has no Debian package; install it
from upstream.

## Checking changes

- `sh -n install.sh`; test it with `HOME=<empty temp dir> sh install.sh`.
- `fuzzel --check-config`
- `~/.config/labwc/scripts/keybinds.py --print`
- `labwc --reconfigure` reloads `rc.xml`; `autostart` runs only at login.
- Restart the bar: `pkill -x sfwbar`. The loop in `autostart` respawns it, so
  do not also start one by hand.
- To preview visuals without touching the live session, run a headless
  `labwc` (`WLR_BACKENDS=headless`) with its own `XDG_RUNTIME_DIR` and capture
  it with `grim`. Hardware widgets there still act on the real machine.

## Git

Commit or push only when asked. Never add secrets; the repo is pushed to
GitHub.
