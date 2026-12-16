#!/bin/sh
# Make NetworkManager (nmcli / nmtui) the default network tool on a device you use, not a server.
# Always asks first. Usage: sh linux/network.sh
set -e
here=$(cd "$(dirname "$0")" && pwd)

if command -v nmcli >/dev/null 2>&1 && systemctl is-enabled -q NetworkManager 2>/dev/null &&
    ! nmcli -t -f TYPE,STATE device | grep -qE '^(wifi|ethernet):unmanaged'; then
    echo "NetworkManager already manages the network. Use nmtui or nmcli."
    exit 0
fi
[ -t 0 ] || { echo "Network not changed (needs a terminal to ask). Run: sh $here/network.sh"; exit 0; }
echo "Use NetworkManager (nmtui / nmcli) for networking? Say no on a server."
echo "The connection drops, and you pick the Wi-Fi and type its password again in nmtui."
[ -n "$SSH_CONNECTION" ] && echo "WARNING: you are on SSH. This can cut you off for good."
printf 'Set it up now? [y/N] '
read -r a
case $a in y | Y | yes) ;; *) echo "Network not changed."; exit 0 ;; esac

# install while still online
command -v nmtui >/dev/null 2>&1 || sudo apt install -y network-manager

backup=/etc/network/backup-$(date +%F-%H%M%S)
if [ -f /etc/network/interfaces ]; then
    sudo mkdir -m 700 "$backup"
    sudo cp -a /etc/network/interfaces "$backup/"
    [ -d /etc/network/interfaces.d ] && sudo cp -a /etc/network/interfaces.d "$backup/"
    for f in /etc/network/interfaces /etc/network/interfaces.d/*; do
        sudo test -f "$f" || continue
        # release the interfaces before their settings are commented out
        for i in $(sudo awk '$1 == "iface" && $2 != "lo" { print $2 }' "$f"); do sudo ifdown "$i" || true; done
        new=$(sudo awk -f "$here/ifupdown-release.awk" "$f")
        printf '%s\n' "$new" | sudo tee "$f" >/dev/null
    done
    echo "Old settings saved in $backup"
fi
# NetworkManager needs the wpa_supplicant service for Wi-Fi; ifupdown setups leave it disabled
systemctl cat wpa_supplicant >/dev/null 2>&1 && sudo systemctl enable --now wpa_supplicant
sudo systemctl enable NetworkManager
sudo systemctl restart NetworkManager
sleep 3
sudo nmtui
nmcli device
echo "To undo: sudo cp -a $backup/. /etc/network/ && sudo reboot"
