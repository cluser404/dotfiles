#!/bin/sh
# Make the next usable audio output the default. Sinks whose only port is
# "not available" (unplugged HDMI/DisplayPort) and ALSA loopback devices
# (virtual, never what you want) are skipped.
cur=$(pactl get-default-sink)
next=$(pactl list sinks | awk -v cur="$cur" '
  /^\tName: /        { name = $2; n++; names[n] = name }
  /^\t\t.*not available/ { dead[name] = 1 }
  /snd_aloop/            { dead[name] = 1 }
  END {
    for (i = 1; i <= n; i++) if (names[i] == cur) at = i
    for (k = 1; k <= n; k++) {
      c = names[(at + k - 1) % n + 1]
      if (!(c in dead) && c != cur) { print c; exit }
    }
  }')
[ -n "$next" ] || exit 0
pactl set-default-sink "$next"

# Streams that are already playing keep their old output (apps like Edge are
# remembered per application), so move them too.
pactl list short sink-inputs | cut -f1 | while read -r id; do
  pactl move-sink-input "$id" "$next"
done
