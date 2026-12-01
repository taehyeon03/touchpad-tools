#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

id -nG | grep -qw input || echo "warning: $USER is not in the 'input' group (sudo usermod -aG input \$USER)"

mkdir -p ~/.local/bin ~/.config/systemd/user
install -m 755 bin/* ~/.local/bin/
install -m 644 systemd/*.service ~/.config/systemd/user/

systemctl --user daemon-reload
systemctl --user enable --now tp-hotkey tp-swipe-lock
echo "installed. tp-typing-guard is toggled by Fn+F5 (toggle-dwt)."
