# touchpad-tools

Small touchpad helpers for Linux laptops running GNOME on Wayland. Built and tested on Ubuntu with GNOME 46.

| Tool | What it does |
|---|---|
| `tp-typing-guard` | Grabs the touchpad while you type and releases it 0.6s after the last key (modifier keys don't count). |
| `tp-hotkey` | Watches for Fn+F5 (sent as F24) and runs `toggle-dwt`. |
| `toggle-dwt` | Cycles the touchpad mode: normal → typing guard → off → normal. Shows an OSD for each change. |
| `tp-osd` | Animated on-screen popup, bottom center. Usage: `tp-osd normal\|typing\|off`. |
| `tp-swipe-lock` | Swipe down with 4 fingers to lock the screen and blank the display, like on a Mac. |

## Install

The tools read `/dev/input` directly, so your user must be in the `input` group:

```bash
sudo usermod -aG input $USER   # log out and back in afterwards
```

Then:

```bash
./install.sh
```

The install script copies everything in `bin/` to `~/.local/bin` and the units in `systemd/` to `~/.config/systemd/user`. It then enables `tp-hotkey` and `tp-swipe-lock`. It leaves `tp-typing-guard` off, because `toggle-dwt` turns that one on and off.

## tp-swipe-lock

It reads the touchpad without grabbing it, so GNOME's own 3-finger gestures keep working. While `tp-typing-guard` holds the touchpad, it sees no events, so a swipe made mid-typing can't lock the screen.

To lock, it calls `org.gnome.ScreenSaver.SetActive(true)`, which locks the session and fades the screen to black. If that call fails, it runs `loginctl lock-session` instead.

You can tune it with environment variables. Set them with `systemctl --user edit tp-swipe-lock`:

```ini
[Service]
Environment=TP_LOCK_FINGERS=4     # 3, 4 or 5
Environment=TP_LOCK_DIR=down      # down or up
Environment=TP_LOCK_DIST=0.30     # share of the touchpad height the swipe must cover
```

To check that it detects your swipes without locking anything:

```bash
TP_LOCK_DRYRUN=1 ~/.local/bin/tp-swipe-lock
```
