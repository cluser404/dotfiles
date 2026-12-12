#!/bin/sh
# One tmux session per kitty window. Closing the window (or detaching)
# ends the session; destroy-unattached is set on this session only.
exec tmux new-session \; set-option destroy-unattached on
