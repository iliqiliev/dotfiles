# Source `ble.sh` if available.
if [ -r ~/.local/share/mise/installs/blesh/global/ble.sh ]; then
    # shellcheck source=/dev/null
    source -- ~/.local/share/mise/installs/blesh/global/ble.sh
fi
