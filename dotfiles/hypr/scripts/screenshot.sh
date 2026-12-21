#!/usr/bin/env bash
# Screenshot to ~/Pictures and the clipboard. Mode: region | window | output.
dir="${XDG_PICTURES_DIR:-$HOME/Pictures}"; mkdir -p "$dir"
file="$dir/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"
case "$1" in
  window) geom=$(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"') ;;
  output) geom="" ;;
  *)      geom=$(slurp) || exit 1 ;;
esac
if [ -n "$geom" ]; then grim -g "$geom" "$file"; else grim -o "$(hyprctl monitors -j | jq -r '.[] | select(.focused).name')" "$file"; fi \
  && wl-copy < "$file" && notify-send -t 2000 "Screenshot saved" "$file"
