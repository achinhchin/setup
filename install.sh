#!/bin/sh
# Set up a new device. Usage: sh install.sh   (re-runnable; never overwrites, backs up to .bak-<date>)
set -e
here=$(cd "$(dirname "$0")" && pwd); d=$(date +%F)
os=$(uname -s)
# Profile: macos | linux-desktop | linux-headless. Override: --desktop | --headless
profile=
case "$os" in
  Darwin) profile=macos ;;
  Linux)
    for a in "$@"; do case "$a" in --desktop) profile=linux-desktop;; --headless) profile=linux-headless;; esac; done
    if [ -z "$profile" ]; then
      if [ -n "$WAYLAND_DISPLAY$DISPLAY" ] || command -v sway >/dev/null 2>&1 || [ -d /usr/share/wayland-sessions ] || [ -d /usr/share/xsessions ]; then profile=linux-desktop; else profile=linux-headless; fi
    fi
    command -v apt >/dev/null 2>&1 || { echo "Only apt-based Linux is automated. Install git curl unzip fish gh yourself, then re-run."; }
    ;;
  *) echo "Unsupported OS: $os"; exit 1 ;;
esac
echo "Detected: $os, profile $profile (override with --desktop / --headless)"
say() { printf '\n== %s\n' "$*"; }

say "Base tools"
if [ "$os" = Darwin ]; then
  command -v brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  brew install git curl fish gh neovim tmux eza fd ripgrep zoxide lazygit tree-sitter-cli
  brew install --cask ghostty 2>/dev/null || echo "ghostty cask not available: install it by hand"
elif command -v apt >/dev/null 2>&1; then
  sudo apt update && sudo apt install -y git curl unzip fish gh
fi

say "Dotfile repos"
clone() { # repo path branch
  if [ -d "$2/.git" ]; then echo "have $2"; return; fi
  [ -e "$2" ] && mv "$2" "$2.bak-$d"
  git clone -b "$3" "https://github.com/achinhchin/$1" "$2" || echo "FAILED: $1 (private? run: gh auth login)"
}
clone nvim      "$HOME/.config/nvim"      master
clone herdr     "$HOME/.config/herdr"     master
clone tmux      "$HOME/.config/tmux"      master
clone ghostty   "$HOME/.config/ghostty"   master
clone fish      "$HOME/.config/fish"      master
clone statusline "$HOME/.claude/statusline" master
clone skill     "$HOME/.claude/skills"    main   # private: needs gh auth login

say "Fonts"
fonts="$HOME/.local/share/fonts"; [ "$os" = Darwin ] && fonts="$HOME/Library/Fonts"
if [ ! -d "$fonts/BlexMono" ]; then
  mkdir -p "$fonts/BlexMono"; t=$(mktemp -d)
  curl -fsSL -o "$t/f.zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/IBMPlexMono.zip
  unzip -oq "$t/f.zip" -d "$fonts/BlexMono"; rm -rf "$t"
fi
echo "Inter, Kanit, Prompt, Noto Symbols: download from fonts.google.com into $fonts (see README)"

if [ "$profile" = linux-desktop ]; then
  say "Linux desktop (sway, mako, fontconfig, helpers)"
  echo "Run once: sudo sh $here/linux/setup-desktop.sh   (ghostty, grim, swaylock... ; Intel HD 4000 block is for old hardware only)"
  sh "$here/linux/link.sh"
  echo "Optional, Linux keyboards only. keyd: git clone https://github.com/achinhchin/keyd ~/.config/keyd && sudo sh ~/.config/keyd/setup.sh"
fi

if [ "$profile" = linux-desktop ]; then
  say "Network (NetworkManager: nmtui / nmcli)"
  sh "$here/linux/network.sh" || echo "FAILED: network setup"
fi

[ "$profile" = macos ] && echo "macOS: skipped sway, mako, keyd, setup-desktop (Linux only)."
[ "$profile" = linux-headless ] && echo "Headless Linux: skipped sway, mako, ghostty and desktop packages."
say "Done. Next: gh auth login, chsh -s \$(command -v fish), then log out and in."
