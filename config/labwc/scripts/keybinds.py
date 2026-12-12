#!/usr/bin/python3 -I
"""Game-style overlay showing the labwc keyboard shortcuts.

Reads rc.xml on every run, so new keybinds appear automatically.
Press the shortcut again, Esc or click to close.
Run with --print to list them in the terminal instead.
"""
import fcntl
import os
import pathlib
import signal
import sys
import xml.etree.ElementTree as ET

RC = pathlib.Path.home() / ".config/labwc/rc.xml"

SECTIONS = ["Apps", "Windows", "Workspaces", "Hardware keys"]

# Built in to labwc and enabled by <default/>; see "man labwc-config"
DEFAULTS = {
    "W-Return": ("Apps", "Open kitty"),
    "A-F3": ("Apps", "Run bemenu"),
    "A-Tab": ("Windows", "Next window"),
    "A-S-Tab": ("Windows", "Previous window"),
    "A-F4": ("Windows", "Close window"),
    "W-a": ("Windows", "Toggle maximise"),
    "W-Arrows": ("Windows", "Fill half of the screen"),
    "A-Arrows": ("Windows", "Move to screen edge"),
    "A-space": ("Windows", "Window menu"),
    "Volume": ("Hardware keys", "Change volume"),
    "Brightness": ("Hardware keys", "Change brightness"),
}

MODIFIERS = {"W": "Super", "A": "Alt", "C": "Ctrl", "S": "Shift"}
KEY_NAMES = {"slash": "/", "space": "Space", "Return": "Enter",
             "Arrows": "\u2190 \u2191 \u2193 \u2192"}


def local(tag):
    return tag.rsplit("}", 1)[-1]


def describe(action):
    name = action.get("name", "?")
    if name == "Execute":
        command = action.get("command") or action.get("execute") or ""
        words = command.split()
        if words:
            words[0] = words[0].rsplit("/", 1)[-1]
            if words[0] == pathlib.Path(__file__).name:
                return "Show this list"
        return "Open " + " ".join(words)
    where = {"left": "previous", "right": "next"}
    to = action.get("to", "?")
    to = where.get(to, to)
    if name == "GoToDesktop":
        return "Go to " + ("workspace " + to if to.isdigit() else to + " workspace")
    if name == "SendToDesktop":
        return "Move window to " + ("workspace " + to if to.isdigit() else to + " workspace")
    extra = [v for k, v in action.attrib.items() if k != "name"]
    return " ".join([name] + extra)


def caps(key):
    """Split "W-Return" into the labels of its keycaps."""
    *mods, last = key.split("-")
    last = KEY_NAMES.get(last, last.upper() if len(last) == 1 else last)
    return [MODIFIERS.get(m, m) for m in mods] + [last]


def bindings():
    """Return (section, keycaps, description) for every shortcut."""
    keyboard = [e for e in ET.parse(RC).getroot() if local(e.tag) == "keyboard"]
    children = [c for k in keyboard for c in k]
    own = {}
    for bind in (c for c in children if local(c.tag) == "keybind"):
        actions = [a for a in bind if local(a.tag) == "action"]
        opens = any(a.get("name") == "Execute" for a in actions)
        text = ", then ".join(describe(a) for a in actions) or "Nothing"
        desktop = any(a.get("name") in ("GoToDesktop", "SendToDesktop")
                      for a in actions)
        own[bind.get("key", "?")] = (
            "Apps" if opens else "Workspaces" if desktop else "Windows", text)
    result = dict(own)
    if not own or any(local(c.tag) == "default" for c in children):
        taken = {k.lower() for k in own}
        result.update({k: v for k, v in DEFAULTS.items()
                       if k.lower() not in taken})
    return [(section, caps(key), text)
            for key, (section, text) in result.items()]


# same greys as the sfwbar palette
CSS = b"""
window { background-color: rgba(10, 11, 13, 0.82); }
#panel {
  background-color: #1c1d21; border: 1px solid #7d8799;
  border-radius: 14px; padding: 28px 36px;
}
label { font-family: "Noto Sans"; color: #b8bac1; font-size: 14px; }
#title { color: #ffffff; font-size: 20px; font-weight: bold; }
#section {
  color: #7d8799; font-size: 12px; font-weight: bold;
  border-bottom: 1px solid #2c2e34; padding-bottom: 6px;
}
#cap {
  color: #ffffff; font-size: 12px; font-weight: bold;
  background-color: #2f3138; border: 1px solid #50535e;
  border-bottom-width: 3px; border-radius: 6px;
  padding: 3px 9px; min-width: 14px;
}
#hint { color: #73767f; font-size: 12px; }
"""


def overlay(rows):
    import gi
    gi.require_version("Gdk", "3.0")
    gi.require_version("Gtk", "3.0")
    gi.require_version("GtkLayerShell", "0.1")
    from gi.repository import Gdk, Gtk, GtkLayerShell

    def label(text, name=None, align=Gtk.Align.START):
        widget = Gtk.Label(label=text, halign=align, valign=Gtk.Align.CENTER)
        if name:
            widget.set_name(name)
        return widget

    provider = Gtk.CssProvider()
    provider.load_from_data(CSS)
    Gtk.StyleContext.add_provider_for_screen(
        Gdk.Screen.get_default(), provider,
        Gtk.STYLE_PROVIDER_PRIORITY_USER + 1)

    window = Gtk.Window()
    GtkLayerShell.init_for_window(window)
    GtkLayerShell.set_layer(window, GtkLayerShell.Layer.OVERLAY)
    for edge in (GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.BOTTOM,
                 GtkLayerShell.Edge.LEFT, GtkLayerShell.Edge.RIGHT):
        GtkLayerShell.set_anchor(window, edge, True)
    GtkLayerShell.set_exclusive_zone(window, -1)  # cover the bar too
    GtkLayerShell.set_keyboard_mode(window,
                                    GtkLayerShell.KeyboardMode.EXCLUSIVE)
    visual = window.get_screen().get_rgba_visual()
    if visual:
        window.set_visual(visual)

    panel = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=22,
                    halign=Gtk.Align.CENTER, valign=Gtk.Align.CENTER)
    panel.set_name("panel")
    panel.add(label("Keyboard shortcuts", "title", Gtk.Align.CENTER))
    columns = Gtk.Box(spacing=48)
    panel.add(columns)
    for section in SECTIONS:
        entries = [r for r in rows if r[0] == section]
        if not entries:
            continue
        grid = Gtk.Grid(row_spacing=10, column_spacing=16,
                        valign=Gtk.Align.START)
        grid.attach(label(section.upper(), "section", Gtk.Align.FILL),
                    0, 0, 2, 1)
        for line, (_, keys, text) in enumerate(entries, 1):
            box = Gtk.Box(spacing=4, halign=Gtk.Align.END)
            for key in keys:
                box.add(label(key, "cap", Gtk.Align.CENTER))
            grid.attach(box, 0, line, 1, 1)
            grid.attach(label(text), 1, line, 1, 1)
        columns.add(grid)
    panel.add(label("Esc or click to close", "hint", Gtk.Align.CENTER))
    window.add(panel)

    def on_key(_, event):
        if event.keyval == Gdk.KEY_Escape:
            Gtk.main_quit()

    window.add_events(Gdk.EventMask.BUTTON_PRESS_MASK)
    window.connect("key-press-event", on_key)
    window.connect("button-press-event", lambda *_: Gtk.main_quit())
    window.connect("destroy", Gtk.main_quit)
    window.show_all()
    Gtk.main()


def close_running():
    """Toggle: if the overlay is already open, close it and return True.

    Otherwise take the lock, which is held until this process exits.
    """
    path = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"),
                        "labwc-keybinds-" + os.environ.get("WAYLAND_DISPLAY", ""))
    global lock
    lock = open(path, "a+")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        lock.seek(0)
        pid = lock.read().strip()
        if pid.isdigit():
            os.kill(int(pid), signal.SIGTERM)
        return True
    lock.truncate(0)
    lock.write(str(os.getpid()))
    lock.flush()
    return False


def main():
    try:
        rows = bindings()
    except (OSError, ET.ParseError) as error:
        rows = []
        print(f"Could not read {RC}: {error}", file=sys.stderr)
        if "--print" in sys.argv:
            return 1
        rows = [("Apps", ["!"], "rc.xml could not be read")]
    if "--print" in sys.argv:
        for _, keys, text in rows:
            print(f"{' + '.join(keys):24}{text}")
    elif not close_running():
        overlay(rows)
    return 0


if __name__ == "__main__":
    sys.exit(main())
