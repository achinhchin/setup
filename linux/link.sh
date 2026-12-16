#!/bin/sh
# Link sway, mako, fontconfig and helper scripts from this repo into $HOME.
# Anything already there that is not our link is moved to <path>.bak-<date>.
set -e
here=$(cd "$(dirname "$0")" && pwd); d=$(date +%F)
link() { # src dst
  mkdir -p "$(dirname "$2")"
  if [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]; then return; fi
  [ -e "$2" ] || [ -L "$2" ] && mv "$2" "$2.bak-$d"
  ln -s "$1" "$2"; echo "linked $2"
}
link "$here/sway/config"          "$HOME/.config/sway/config"
link "$here/mako/config"          "$HOME/.config/mako/config"
link "$here/fontconfig/fonts.conf" "$HOME/.config/fontconfig/fonts.conf"
for f in "$here"/bin/*; do link "$f" "$HOME/.local/bin/$(basename "$f")"; done
fc-cache -f 2>/dev/null || true
