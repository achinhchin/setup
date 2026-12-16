#!/bin/sh
# System packages for the sway / ghostty / nvim / tmux setup. Run: sudo sh ~/setup-desktop.sh
set -e
apt update
apt install -y ghostty wl-clipboard xdg-utils unzip nodejs npm cmake python3-venv \
    imagemagick ghostscript grim slurp swaylock brightnessctl pulseaudio-utils
update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator /usr/bin/ghostty 60
update-alternatives --set x-terminal-emulator /usr/bin/ghostty

# Only for Intel HD 4000 (Ivy Bridge); other GPUs skip this block.
if lspci 2>/dev/null | grep -qiE "VGA.*Intel.*(HD Graphics 4000|Ivy Bridge)|VGA.*Ivy Bridge"; then
# Intel HD 4000 reports OpenGL 4.2 and Ghostty refuses to start below 4.3
cat > /usr/local/bin/ghostty <<'W'
#!/bin/sh
exec env MESA_GL_VERSION_OVERRIDE=4.3 MESA_GLSL_VERSION_OVERRIDE=430 /usr/bin/ghostty "$@"
W
chmod 755 /usr/local/bin/ghostty
update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator /usr/local/bin/ghostty 70
update-alternatives --set x-terminal-emulator /usr/local/bin/ghostty
fi
