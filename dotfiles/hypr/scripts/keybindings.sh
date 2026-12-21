#!/usr/bin/env bash
# SUPER + K: list every described keybinding in a searchable menu.
p=$(pidof wofi) && { kill $p; exit 0; }  # pidof is ~10x faster than pkill
hyprctl binds -j | jq -r '
  def bit($b): (((.modmask / $b) | floor) % 2) == 1;
  .[] | select(.description != "")
  | ([ (if bit(64) then "SUPER" else empty end),
       (if bit(4)  then "CTRL"  else empty end),
       (if bit(8)  then "ALT"   else empty end),
       (if bit(1)  then "SHIFT" else empty end),
       (.key | sub("^mouse:272$"; "LMB") | sub("^mouse:273$"; "RMB") | ascii_upcase) ]
     | join(" + ")) as $keys
  | "\($keys)\t\(.description)"' \
  | column -t -s $'\t' \
  | wofi --dmenu -i -p "Keybindings" --width 900 --height 650 >/dev/null
