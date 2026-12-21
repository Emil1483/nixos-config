#!/usr/bin/env bash
# SUPER + CTRL + SHIFT + SPACE: Omarchy-style theme picker, a grid of previews.
# Previews come from themes/<name>/preview.png if present, otherwise they're
# drawn from the theme's colors (theme-preview.sh) and cached in current/previews/.
pkill wofi && exit 0
root="$HOME/.config/omarchy"
scripts="$HOME/.config/hypr/scripts"
cache="$root/current/previews"; mkdir -p "$cache"
current=$(cat "$root/current/name" 2>/dev/null)

lines=() names=() selected=0
for colors in "$root"/themes/*/colors; do
  dir=$(dirname "$colors"); name=$(basename "$dir")
  img="$dir/preview.png"
  if [ ! -f "$img" ]; then
    img="$cache/$name.png"
    [ "$img" -nt "$colors" ] && [ "$img" -nt "$scripts/theme-preview.sh" ] \
      || "$scripts/theme-preview.sh" "$dir" "$img"
  fi
  [ "$name" = "$current" ] && selected=${#lines[@]}
  lines+=("img:$img:text:"); names+=("$name")
done

# Put the current theme first, so it's preselected.
order=("$selected"); for i in "${!lines[@]}"; do [ "$i" = "$selected" ] || order+=("$i"); done

choice=$(for i in "${order[@]}"; do printf '%s\n' "${lines[$i]}"; done \
  | wofi --dmenu -I --hide-search -p Theme --columns 3 --width 960 --height 720 \
         --style "$root/current/wofi-grid.css" \
         -D image_size=280) || exit 0

for i in "${!lines[@]}"; do
  [ "${lines[$i]}" = "$choice" ] && exec "$scripts/theme-set.sh" "${names[$i]}"
done
