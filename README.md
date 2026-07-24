# custom-grub-theme

A from-scratch GRUB2 theme: your own background photo, clean typography, and
a soft translucent highlight on the selected boot entry. Built as a plain
`theme.txt` + image files, so it's easy to read and safe to modify.

Nothing here touches `grub-install` or the boot sector — it only adds a new
theme folder and regenerates GRUB's config file, with a check before that
file is ever overwritten.

## Features
- Full custom background image (swap it any time, no rebuild needed)
- Clean sans-serif menu text instead of GRUB's default bitmap font
- Soft translucent rounded highlight on the selected entry
- Slots for per-OS icons (Windows/Linux/etc.)
- Installer validates your config instead of just trusting it, so a typo or
  a commented-out line gets caught instead of silently failing

## What's in here
| File | Purpose |
|---|---|
| `theme.txt` | The theme definition — layout, fonts, colors |
| `background.jpg` | Placeholder gradient — swap for your own photo |
| `select_*.png` | 9-slice tiles for the translucent highlight box |
| `install.sh` | Installs everything and safely regenerates GRUB's config |

## Install
```bash
git clone https://github.com/<your-username>/custom-grub-theme.git
cd custom-grub-theme
chmod +x install.sh
sudo ./install.sh
```
It backs up your current config, copies the theme to
`/boot/grub/themes/custom`, converts DejaVu Sans to GRUB's font format if
it's installed, then loops until it can **confirm** (not just assume) that
`GRUB_THEME` and `GRUB_TERMINAL_OUTPUT="gfxterm"` are actually active in
`/etc/default/grub` before it will touch your real `grub.cfg`.

## Use your own picture
```bash
convert yourphoto.jpg -resize 1920x1080^ -gravity center -extent 1920x1080 background.jpg
sudo cp background.jpg /boot/grub/themes/custom/background.jpg
```
No config edit, no regenerating — GRUB reads it fresh at every boot.

## Customizing further
Edit `/boot/grub/themes/custom/theme.txt` (colors, fonts, spacing, menu
position), then:
```bash
sudo grub-mkconfig -o /tmp/grub-test.cfg   # test first
sudo cp /tmp/grub-test.cfg /boot/grub/grub.cfg   # only if it looked clean
```

## Troubleshooting: "it boots fine but the theme never shows up"
This is almost always `/etc/default/grub` not actually taking the edit.
Check directly rather than guessing:
```bash
grep -i theme /boot/grub/grub.cfg          # does the built config reference it at all?
ls -la /boot/grub/themes/custom/           # are the files actually there?
grep -E "GRUB_THEME|GRUB_TERMINAL_OUTPUT" /etc/default/grub
```
Common causes: the `GRUB_THEME` line is still commented out with `#`, has a
space around the `=` (breaks the assignment silently), or the path doesn't
exactly match `/boot/grub/themes/custom/theme.txt`. Re-running `install.sh`
now catches all three automatically instead of letting them slip through.

## Reverting everything
```bash
sudo cp /etc/default/grub.bak /etc/default/grub
sudo cp /boot/grub/grub.cfg.bak /boot/grub/grub.cfg
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

## License
MIT — see [LICENSE](LICENSE).
