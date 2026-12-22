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
colors=$("$(dirname "$0")/theme-colors.sh" "$name" 2>/dev/null || true)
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

# Light or dark, for apps that follow the desktop's preference (Chrome via
# the desktop portal, GTK/libadwaita apps). Themes converted from Omarchy say
# so; for the others, decide by how bright the background is.
mode=${c[mode]:-}
if [ -z "$mode" ]; then
  b=${c[bg]#\#}
  lum=$(( (299 * 16#${b:0:2} + 587 * 16#${b:2:2} + 114 * 16#${b:4:2}) / 1000 ))
  mode=dark; [ $lum -gt 128 ] && mode=light
fi
c[mode]=$mode
# GTK3 theme for gtk-3.0/settings.ini (dconf gets the same in the reload step)
c[gtk_theme]=Adwaita-dark c[prefer_dark]=1
[ "$mode" = light ] && c[gtk_theme]=Adwaita c[prefer_dark]=0
mkdir -p "$out"
for tpl in "$root"/templates/*; do
  s=$(<"$tpl")
  for k in "${!c[@]}"; do
    s=${s//"{{${k}_hex}}"/${c[$k]#\#}}
    s=${s//"{{$k}}"/${c[$k]}}
  done
  printf '%s\n' "$s" > "$out/.tmp"
  dest="$out/$(basename "$tpl")"
  # Terminator saves its Preferences window into this same file. Keep
  # those changes: only the keys the template fills from the theme (the
  # colors) are replaced, in every profile; everything else stays as
  # Terminator left it. Delete the file to start over from the template.
  if [ "$(basename "$tpl")" = terminator.config ] && [ -s "$dest" ]; then
    awk '
      FNR == 1 { f++ }
      # template: keys whose value comes from the theme
      f == 1 { if ($0 ~ /^[ \t]*[a-z_]+[ \t]*=.*\{\{/) theme[$1] = 1; next }
      # rendered template: their values for this theme
      f == 2 {
        if ($0 ~ /^[ \t]*[a-z_]+[ \t]*=/ && ($1 in theme)) {
          k = $1; sub(/^[^=]*=[ \t]*/, ""); val[k] = $0
        }
        next
      }
      # current file: swap in the new values, add any that are missing
      /^[ \t]*\[/ {
        flush()
        h = $0; gsub(/[ \t]/, "", h); d = match(h, /[^[]/) - 1
        if (d == 1) top = h
        inprof = (top == "[profiles]" && d == 2)
        print; next
      }
      inprof && /^[ \t]*[a-z_]+[ \t]*=/ && ($1 in val) {
        match($0, /^[ \t]*/); print substr($0, 1, RLENGTH) $1 " = " val[$1]
        seen[$1] = 1; next
      }
      { print }
      function flush(  k) {
        if (inprof) for (k in val) if (!(k in seen)) print "    " k " = " val[k]
        split("", seen)
      }
      END { flush() }
    ' "$tpl" "$out/.tmp" "$dest" > "$out/.tmp2" && mv "$out/.tmp2" "$out/.tmp"
  fi
  mv "$out/.tmp" "$dest"
done
printf '%s\n' "$name" > "$out/name"
printf '%s\n' "${c[bg]}" > "$out/bg-color"

# Changing theme resets the background to the theme's first image.
if [ "$name" != "$(cat "$out/background-theme" 2>/dev/null)" ]; then
  rm -f "$out/background"
  printf '%s\n' "$name" > "$out/background-theme"
fi

printf '%s\n' "${c[mode]}" > "$out/mode"
if command -v dconf >/dev/null; then
  dconf write /org/gnome/desktop/interface/color-scheme "'prefer-${c[mode]}'" 2>/dev/null || true
  dconf write /org/gnome/desktop/interface/gtk-theme "'${c[gtk_theme]}'" 2>/dev/null || true
fi

[ $reload = 1 ] || exit 0
"$HOME/.config/hypr/scripts/background.sh" apply
# Wayle reloads when its config changes; touch it so the new colors
# (an imported file) are picked up.
touch "$HOME/.config/wayle/config.toml" 2>/dev/null || true
hyprctl reload >/dev/null 2>&1 || true    # border colors
# Terminator runs as one process serving every window, so it never rereads
# its config on its own; its DBus reload_configuration recolors all open
# terminals (and new windows) right away.
for bus in $(busctl --user list --no-legend 2>/dev/null | awk '$1 ~ /^net\.tenshu\.Terminator2/ {print $1}'); do
  busctl --user call "$bus" /net/tenshu/Terminator2 "$bus" reload_configuration >/dev/null 2>&1 || true
done
[ $# -gt 0 ] && notify-send -t 2000 "Theme: ${c[name]:-$name}"
exit 0
