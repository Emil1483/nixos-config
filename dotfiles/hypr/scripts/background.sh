#!/usr/bin/env bash
# background.sh apply   show the current background (used by theme-set.sh)
# background.sh next    cycle to the theme's next image (SUPER + CTRL + SPACE)
# Images come from Omarchy's wallpapers for the theme (~/.local/share/omarchy/
# themes/<theme>/backgrounds, linked by home-manager) plus your own in
# ~/.config/omarchy/themes/<theme>/backgrounds/. A theme
# without images gets a solid background in its own color.
root="$HOME/.config/omarchy"; out="$root/current"
name=$(cat "$out/name" 2>/dev/null || echo tokyo-night)
mapfile -t imgs < <(find -L "$HOME/.local/share/omarchy/themes/$name/backgrounds" "$root/themes/$name/backgrounds" -maxdepth 1 -type f \
  \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | sort)

current=$(readlink "$out/background" 2>/dev/null || true)
if [ "${1:-apply}" = next ] && [ ${#imgs[@]} -gt 0 ]; then
  next=${imgs[0]}
  for i in "${!imgs[@]}"; do
    [ "${imgs[$i]}" = "$current" ] && next=${imgs[$(( (i + 1) % ${#imgs[@]} ))]}
  done
  ln -sfn "$next" "$out/background"
elif [ ${#imgs[@]} -gt 0 ] && [ ! -e "$out/background" ]; then
  ln -sfn "${imgs[0]}" "$out/background"
fi

pkill swaybg || true
if [ -e "$out/background" ]; then
  setsid -f swaybg -i "$out/background" -m fill >/dev/null 2>&1
else
  setsid -f swaybg -c "$(cat "$out/bg-color" 2>/dev/null || echo '#1a1b26')" >/dev/null 2>&1
  [ "${1:-}" = next ] && notify-send -t 2500 "No backgrounds for this theme" "Add images to ~/.config/omarchy/themes/$name/backgrounds/"
fi
exit 0
