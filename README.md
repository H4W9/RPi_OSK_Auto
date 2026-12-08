# osk-auto

Keeps the Raspberry Pi on-screen keyboard (squeekboard) collapsed while a physical keyboard is connected, and lets it pop up by itself again when there is none. You can still open it any time with the keyboard button on the taskbar.

Made for Raspberry Pi OS (Bookworm / Trixie, labwc desktop) on a touchscreen, where squeekboard otherwise pops up for every text box even when you have a real keyboard.

## Install

```bash
git clone https://github.com/H4W9/RPi_OSK_Auto.git
cd RPi_OSK_Auto
./install.sh
```

It installs for your user only (no sudo): the script goes to `~/.local/bin/osk-auto`, and `~/.config/autostart/osk-auto.desktop` starts it at every login. The installer also starts it right away.

To remove it, and get the normal pop-up behaviour back:

```bash
./install.sh --remove
```

## How it works

Every 2 seconds it looks at `/proc/bus/input/devices` for a physical keyboard:

| | |
|---|---|
| Keyboard connected | The GNOME setting `org.gnome.desktop.a11y.applications screen-keyboard-enabled` is turned off, and the keyboard is collapsed. squeekboard then no longer pops up on its own, but the taskbar button still shows it. |
| No keyboard | The setting is turned on again: the keyboard pops up when a text box gets focus, as normal. |

A physical keyboard is an input device with letter keys **and** keyboard lights (Caps Lock). Touchscreens often report letter keys too, but have no lights, so they don't count.

A wireless receiver counts as connected while it is plugged in, even if its keyboard is switched off; there is no way to tell from the Pi.

## Check what it sees

```bash
~/.local/bin/osk-auto --status
```

```
physical keyboards: Logitech USB Receiver
automatic pop-up: false
```

## Requirements

Python 3, `gsettings` and `busctl` (all part of Raspberry Pi OS Desktop), and squeekboard. It does not change the on-screen keyboard mode in raspi-config (Always On / Autodetect / Always Off); leave that on Always On or Autodetect.

Apps can still show the keyboard themselves (the same way the taskbar button does), and osk-auto leaves it open when they do.

## License

MIT
