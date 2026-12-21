#!/usr/bin/env bash
# theme-preview.sh <theme-dir> <out.png>
# Draws a small mock desktop in the theme's colors for the theme picker.
# A theme can ship its own preview.png instead (used as-is).
set -euo pipefail
dir=$1 out=$2
declare -A c
while IFS='=' read -r k v; do [[ $k =~ ^[a-z_]+$ ]] && c[$k]=$v; done < "$dir/colors"
IFS=: read -ra pal <<<"${c[palette]}"

# The theme's first wallpaper as the desktop, or a solid color without one.
name=$(basename "$dir")
wall=$(find -L "$dir/backgrounds" "$HOME/.local/share/omarchy/themes/$name/backgrounds" -maxdepth 1 -type f \
  \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" \) 2>/dev/null | sort | head -1)
if [ -n "$wall" ]; then
  args=("$wall" -resize "480x300^" -gravity center -extent 480x300 -gravity northwest)
else
  args=(-size 480x300 "xc:${c[bg]}")
fi
# top bar with workspace dots, clock and status icons
args+=(-fill "${c[bg]}" -draw "rectangle 0,0 480,18")
for i in 0 1 2 3; do
  col=${c[muted]}; [ $i = 0 ] && col=${c[fg]}
  args+=(-fill "$col" -draw "circle $((14 + i * 14)),9 $((17 + i * 14)),9")
done
args+=(-fill "${c[fg]}" -draw "roundrectangle 214,6 266,12 2,2")
for i in 0 1 2; do args+=(-fill "${c[fg]}" -draw "circle $((430 + i * 14)),9 $((433 + i * 14)),9"); done

# focused terminal window (accent border) with colored "code" lines
args+=(-fill "${c[bg]}" -stroke "${c[accent]}" -strokewidth 3 -draw "rectangle 14,30 262,286" -stroke none)
y=50
for spec in "accent 60 green 90" "magenta 40 fg 120" "yellow 80" "cyan 50 fg 70 red 40" "green 110" \
            "fg 30 accent 90" "orange 70 muted 60" "magenta 50 cyan 60" "fg 140" "red 40 yellow 50"; do
  x=30; set -- $spec
  while [ $# -gt 0 ]; do
    args+=(-fill "${c[$1]}" -draw "roundrectangle $x,$y $((x + $2)),$((y + 8)) 3,3"); x=$((x + $2 + 10)); shift 2
  done
  y=$((y + 22))
done

# second window: palette swatches
args+=(-fill "${c[surface]}" -stroke "${c[muted]}" -strokewidth 2 -draw "rectangle 276,30 466,286" -stroke none)
for i in $(seq 0 15); do
  col=$((i % 4)); row=$((i / 4))
  x=$((292 + col * 42)); yy=$((48 + row * 58))
  args+=(-fill "${pal[$i]}" -draw "roundrectangle $x,$yy $((x + 32)),$((yy + 44)) 4,4")
done

# name strip underneath
args+=(-background "${c[bg]}" -gravity north -extent 480x344 -gravity south
       -font CaskaydiaMono-NF-Bold -pointsize 24 -fill "${c[fg]}" -annotate +0+8 "${c[name]:-$(basename "$dir")}")

magick "${args[@]}" "$out"
