# Custom GRUB theme

Your own background photo, clean typography, and a soft translucent highlight
on the selected boot entry. Nothing here touches `grub-install` or the boot
sector — it only ever adds a new theme folder and regenerates GRUB's config
file (with a safety check before that file is ever overwritten).

## What's in here
- `theme.txt` — the theme definition (layout, fonts, colors)
- `background.jpg` — **placeholder gradient — swap this for your own photo**
- `select_*.png` — the 9-slice tiles for the translucent highlight box
- `install.sh` — copies everything into place, converts a font, and walks
  you through regenerating GRUB's config safely

## Install
```bash
chmod +x install.sh
sudo ./install.sh
```
It backs up your current config, copies the theme to
`/boot/grub/themes/custom`, converts DejaVu Sans to GRUB's font format if
it's installed, prints the lines you need to add to `/etc/default/grub`,
and asks for confirmation before it ever touches your real `grub.cfg`.

## Swap in your own picture
Crop it to your screen's resolution first so it doesn't stretch:
```bash
convert yourphoto.jpg -resize 1920x1080^ -gravity center -extent 1920x1080 background.jpg
sudo cp background.jpg /boot/grub/themes/custom/background.jpg
```
No config edit and no regenerating needed — GRUB reads it fresh at every boot.

## Changing the look further
Edit `/boot/grub/themes/custom/theme.txt` directly (colors, fonts, spacing,
menu position), then:
```bash
sudo grub-mkconfig -o /tmp/grub-test.cfg   # test first
sudo cp /tmp/grub-test.cfg /boot/grub/grub.cfg   # only if it looked clean
```
Want the highlight box more/less opaque, a different color, more rounded, or
square corners instead? Ask and it can be regenerated to match.

## Reverting everything
```bash
sudo cp /etc/default/grub.bak /etc/default/grub
sudo cp /boot/grub/grub.cfg.bak /boot/grub/grub.cfg
```
