#!/usr/bin/env bash
# Installs the custom GRUB theme safely:
# - only ever copies files into a NEW theme folder (nothing existing is touched)
# - converts a font if DejaVu is available
# - asks for confirmation before touching /boot/grub/grub.cfg
set -euo pipefail

THEME_DIR="/boot/grub/themes/custom"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -ne 0 ]]; then
  echo "Run this with sudo: sudo ./install.sh"
  exit 1
fi

echo "==> Backing up current GRUB config (skipped if a backup already exists)"
cp -n /etc/default/grub /etc/default/grub.bak 2>/dev/null || true
cp -n /boot/grub/grub.cfg /boot/grub/grub.cfg.bak 2>/dev/null || true

echo "==> Installing theme files to $THEME_DIR"
mkdir -p "$THEME_DIR"
cp "$SRC_DIR"/theme.txt "$SRC_DIR"/background.jpg "$SRC_DIR"/select_*.png "$THEME_DIR"/

DEJAVU="/usr/share/fonts/TTF/DejaVuSans.ttf"
DEJAVU_BOLD="/usr/share/fonts/TTF/DejaVuSans-Bold.ttf"
if [[ -f "$DEJAVU" && -f "$DEJAVU_BOLD" ]]; then
  echo "==> Converting DejaVu Sans to GRUB's .pf2 format"
  grub-mkfont -o "$THEME_DIR/dejavu16.pf2" -s 16 "$DEJAVU"
  grub-mkfont -o "$THEME_DIR/dejavubold16.pf2" -s 16 "$DEJAVU_BOLD"
else
  echo "==> DejaVu Sans not found. Install it with: sudo pacman -S ttf-dejavu"
  echo "    then re-run this script (or point grub-mkfont at any TTF you already have)."
fi

echo
echo "==> Now add these lines to /etc/default/grub (open it in your editor):"
echo
echo '  GRUB_TERMINAL_OUTPUT="gfxterm"'
echo '  GRUB_GFXMODE=1920x1080,auto'
echo '  GRUB_GFXPAYLOAD_LINUX=keep'
echo "  GRUB_THEME=\"$THEME_DIR/theme.txt\""
echo
read -rp "Added those lines and saved the file? [y/N] " ans
if [[ "$ans" != "y" && "$ans" != "Y" ]]; then
  echo "No problem — edit /etc/default/grub, then re-run this script to continue."
  exit 0
fi

echo "==> Test-generating grub.cfg to a temp file first (your real config is not touched yet)"
grub-mkconfig -o /tmp/grub-test.cfg

echo
echo "==> Written to /tmp/grub-test.cfg — skim the output above for errors."
read -rp "Looked clean? Apply it to /boot/grub/grub.cfg now? [y/N] " ans2
if [[ "$ans2" == "y" || "$ans2" == "Y" ]]; then
  cp /tmp/grub-test.cfg /boot/grub/grub.cfg
  echo "Done. Reboot to see the new theme."
else
  echo "Not applied — your real grub.cfg is untouched. Re-run this script anytime."
fi
