# setup

Bring up a new device with my environment. No secrets in this repo.

```sh
git clone https://github.com/achinhchin/setup && sh setup/install.sh
```

- `install.sh`: base tools, fish, gh, the dotfile repos (nvim, herdr, tmux, ghostty, fish, statusline, skill), BlexMono Nerd Font. Existing files are moved to `<path>.bak-<date>`, never overwritten.
- `linux/` (Linux only): `sway/`, `mako/` (notifications), `fontconfig/`, `bin/` helpers, linked into `$HOME` by `link.sh`; `setup-desktop.sh` installs apt packages.
- Fonts to add by hand from Google Fonts: Inter, Kanit, Prompt, Noto Symbols.
- Per device: `install.sh` detects macOS, Linux desktop or headless Linux (override with `--desktop` or `--headless`). macOS and headless skip sway, mako and ghostty. `setup-desktop.sh` only applies the OpenGL workaround on Intel HD 4000. `mkey` finds the backlight devices itself. `ts` is a placeholder for tmux.
- Not here: keyd (own repo), systemd user units (server-specific).
- Network (Linux desktop only, never headless/server): `linux/network.sh` asks first, then hands networking to NetworkManager (`nmtui`, `nmcli`). Old `/etc/network` settings are backed up.
