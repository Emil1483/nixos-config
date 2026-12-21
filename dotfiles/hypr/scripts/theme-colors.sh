#!/usr/bin/env bash
# Resolves themes for theme-set.sh and theme-menu.sh.
#   theme-colors.sh <name>   print the path of the theme's `colors` file
#   theme-colors.sh --list   print every available theme name
#
# Themes come from two places:
#   ~/.config/omarchy/themes/<name>/colors        hand-made, in this repo (win)
#   ~/.local/share/omarchy/themes/<name>/colors.toml   shipped with Omarchy;
#       converted to the `colors` format on demand and cached in
#       omarchy/current/themes/<name>/colors (git-ignored).
set -euo pipefail
root="$HOME/.config/omarchy"
upstream="$HOME/.local/share/omarchy/themes"
cache="$root/current/themes"

if [ "${1:-}" = --list ]; then
  { for f in "$root"/themes/*/colors "$upstream"/*/colors.toml; do
      [ -f "$f" ] && basename "$(dirname "$f")"
    done; } | sort -u
  exit 0
fi

name=${1:?usage: theme-colors.sh <name>|--list}
[ -f "$root/themes/$name/colors" ] && { echo "$root/themes/$name/colors"; exit 0; }
toml="$upstream/$name/colors.toml"
[ -f "$toml" ] || exit 1
out="$cache/$name/colors"
[ "$out" -nt "$toml" ] && [ "$out" -nt "$0" ] && { echo "$out"; exit 0; }

declare -A t
while IFS= read -r line; do
  [[ $line =~ ^([a-z_]+)[[:space:]]*=[[:space:]]*\"([^\"]*)\" ]] && t[${BASH_REMATCH[1]}]=${BASH_REMATCH[2]}
done < "$toml"
g() { local k; for k in "$@"; do [ -n "${t[$k]:-}" ] && { printf '%s' "${t[$k]}"; return; }; done; }

# "rose-pine" -> "Rose Pine"
title=$(sed -E 's/(^|-)([a-z])/\1\u\2/g; s/-/ /g' <<<"$name")

# The 16 terminal colors. colors.toml has no black/white, so take them from
# the foreground/muted shades, flipped for light themes.
if [ "$(g mode)" = light ]; then
  c0=$(g light_foreground foreground) c7=$(g muted dark_foreground)
  c8=$(g dark_foreground muted)       c15=$(g selection muted)
else
  c0=$(g muted selection)             c7=$(g foreground)
  c8=$(g dark_foreground muted)       c15=$(g bright_foreground foreground)
fi
pal=("$c0" "$(g red)" "$(g green)" "$(g yellow)" "$(g blue)" "$(g magenta)" "$(g cyan)" "$c7"
     "$c8" "$(g bright_red red)" "$(g bright_green green)" "$(g bright_yellow yellow)"
     "$(g bright_blue blue)" "$(g bright_magenta magenta)" "$(g bright_cyan cyan)" "$c15")

mkdir -p "$(dirname "$out")"
{
  echo "name=$title"
  echo "mode=$(g mode)"
  echo "bg=$(g background)"
  echo "surface=$(g lighter_background selection)"
  echo "muted=$(g dark_foreground muted)"
  echo "fg=$(g foreground)"
  echo "fg_bright=$(g bright_foreground foreground)"
  echo "accent=$(g accent blue)"
  for k in red green yellow orange magenta cyan; do echo "$k=$(g "$k" red)"; done
  (IFS=:; echo "palette=${pal[*]}")
} > "$out.tmp" && mv "$out.tmp" "$out"
echo "$out"
