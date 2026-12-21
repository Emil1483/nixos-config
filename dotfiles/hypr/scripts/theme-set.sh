#!/usr/bin/env bash
# Omarchy-style theme switcher.
#   theme-set.sh <name>      switch to a theme (a folder in ~/.config/omarchy/themes)
#   theme-set.sh             re-apply the current theme (used at login)
#   theme-set.sh --no-reload <name>   only generate files (used by home-manager)
#
# Renders every file in omarchy/templates/ with the theme's colors into
# omarchy/current/ (git-ignored), which the app configs point at, then
# reloads the running apps.
set -euo pipefail
reload=1
[ "${1:-}" = --no-reload ] && { reload=0; shift; }

root="$HOME/.config/omarchy"
out="$root/current"
name="${1:-$(cat "$out/name" 2>/dev/null || echo tokyo-night)}"
colors="$root/themes/$name/colors"
if [ ! -f "$colors" ]; then
  echo "unknown theme: $name" >&2
  [ $reload = 1 ] && notify-send "Unknown theme: $name"
  exit 1
fi

declare -A c
while IFS='=' read -r k v; do
  [[ $k =~ ^[a-z_]+$ ]] && c[$k]=$v
done < "$colors"

# Derived colors for templates that need more than the theme lists:
#   blue      the 5th terminal palette color
#   elevated  surface mixed 30% toward muted (raised panels, e.g. bar buttons)
IFS=: read -ra pal <<< "${c[palette]}"
c[blue]=${pal[4]:-${c[accent]}}
mix() { # mix #rrggbb #rrggbb percent-of-second
  local a=${1#\#} b=${2#\#} out="#" i x y
  for i in 0 2 4; do
    x=$((16#${a:i:2})); y=$((16#${b:i:2}))
    out+=$(printf '%02x' $(( x + (y - x) * $3 / 100 )))
  done
  printf '%s' "$out"
}
c[elevated]=$(mix "${c[surface]}" "${c[muted]}" 30)

mkdir -p "$out"
for tpl in "$root"/templates/*; do
  s=$(<"$tpl")
  for k in "${!c[@]}"; do
    s=${s//"{{${k}_hex}}"/${c[$k]#\#}}
    s=${s//"{{$k}}"/${c[$k]}}
  done
  printf '%s\n' "$s" > "$out/.tmp" && mv "$out/.tmp" "$out/$(basename "$tpl")"
done
printf '%s\n' "$name" > "$out/name"
printf '%s\n' "${c[bg]}" > "$out/bg-color"

# Changing theme resets the background to the theme's first image.
if [ "$name" != "$(cat "$out/background-theme" 2>/dev/null)" ]; then
  rm -f "$out/background"
  printf '%s\n' "$name" > "$out/background-theme"
fi

[ $reload = 1 ] || exit 0
"$HOME/.config/hypr/scripts/background.sh" apply
# Wayle reloads when its config changes; touch it so the new colors
# (an imported file) are picked up.
touch "$HOME/.config/wayle/config.toml" 2>/dev/null || true
hyprctl reload >/dev/null 2>&1 || true    # border colors
[ $# -gt 0 ] && notify-send -t 2000 "Theme: ${c[name]:-$name}" "Open terminals pick it up when reopened."
exit 0
