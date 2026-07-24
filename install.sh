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

GRUB_DEFAULT_FILE="/etc/default/grub"

# Loop until GRUB_THEME + gfxterm are actually CONFIRMED present in the file
# (rather than just trusting a "yes I did it" answer) -- an uncommented line,
# a stray space around '=', or a typo'd path all fail silently otherwise,
# which is the most common reason the theme never shows up.
while true; do
  echo
  echo "==> Add/confirm these lines are in $GRUB_DEFAULT_FILE (no spaces around '=', no leading '#'):"
  echo
  echo '  GRUB_TERMINAL_OUTPUT="gfxterm"'
  echo '  GRUB_GFXMODE=1920x1080,auto'
  echo '  GRUB_GFXPAYLOAD_LINUX=keep'
  echo "  GRUB_THEME=\"$THEME_DIR/theme.txt\""
  echo
  read -rp "Press Enter once saved (Ctrl+C to stop here): "

  if grep -qE '^\s*GRUB_THEME="?'"$THEME_DIR"'/theme\.txt"?' "$GRUB_DEFAULT_FILE" \
     && grep -qE '^\s*GRUB_TERMINAL_OUTPUT="?gfxterm"?' "$GRUB_DEFAULT_FILE"; then
    echo "==> Found both lines active in $GRUB_DEFAULT_FILE. Good."
    break
  else
    echo "==> Didn't find both lines active yet (commented out, typo'd, or a stray space around '=' fails silently). Check it and try again."
  fi
done

echo "==> Test-generating grub.cfg to a temp file first (your real config is not touched yet)"
grub-mkconfig -o /tmp/grub-test.cfg

if ! grep -q "$THEME_DIR/theme.txt" /tmp/grub-test.cfg; then
  echo "==> /tmp/grub-test.cfg doesn't reference the theme even though the config lines look right."
  echo "    Not applying it. Open /tmp/grub-test.cfg and check by hand before proceeding."
  exit 1
fi

echo
echo "==> Confirmed: /tmp/grub-test.cfg correctly references the theme. Skim the output above for errors too."
read -rp "Looked clean? Apply it to /boot/grub/grub.cfg now? [y/N] " ans2
if [[ "$ans2" == "y" || "$ans2" == "Y" ]]; then
  cp /tmp/grub-test.cfg /boot/grub/grub.cfg
  echo "Done. Reboot to see the new theme."
else
  echo "Not applied — your real grub.cfg is untouched. Re-run this script anytime."
fi
