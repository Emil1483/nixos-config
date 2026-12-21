#!/usr/bin/env bash
# SUPER + CTRL + SHIFT + SPACE: theme picker, a fanned deck of cards.
# Each card is a theme's wallpaper with a terminal in front (theme-preview.sh).
# The selected card lies on top in the middle; its neighbours fan out to the
# sides underneath it, smaller and dimmer the further away they are.
#   ← / → (or h / l)  browse      Enter  apply      Esc / q  close
#
# A menu can't overlap entries, so every "deck" (one per selected theme) is
# pre-rendered to an image and flipped through in imv. Cards and decks are
# cached in omarchy/current/picker/ and only redrawn when a theme changes.
pidfile="${XDG_RUNTIME_DIR:-/tmp}/theme-menu.pid"
if p=$(cat "$pidfile" 2>/dev/null) && kill "$p" 2>/dev/null; then rm -f "$pidfile"; exit 0; fi

root="$HOME/.config/omarchy"
scripts="$HOME/.config/hypr/scripts"
cache="$root/current/picker"; mkdir -p "$cache/cards" "$cache/deck"
current=$(cat "$root/current/name" 2>/dev/null)
W=1600 H=760   # picker window, also the deck image size

mapfile -t names < <("$scripts/theme-colors.sh" --list)
n=${#names[@]}

# --- cards: one per theme ---------------------------------------------------
stale=0
for name in "${names[@]}"; do
  colors=$("$scripts/theme-colors.sh" "$name") || continue
  card="$cache/cards/$name.png"
  if [ ! "$card" -nt "$colors" ] || [ ! "$card" -nt "$scripts/theme-preview.sh" ]; then
    stale=1; "$scripts/theme-preview.sh" "$(dirname "$colors")" "$card" &
  fi
done
wait

# --- decks: one per selected theme ------------------------------------------
# Redrawn when any card changed, or the theme list or this script did.
stamp="${names[*]} $(stat -c %Y "$0")"
[ "$stamp" = "$(cat "$cache/deck/.stamp" 2>/dev/null)" ] || stale=1

# Cover-flow layout: the selected card faces you in the middle with an accent
# border; the next ones on each side are turned away in perspective and
# stacked behind it, each peeking out a little further and a little darker.
CW=960 CH=600                     # front card (cards are drawn at this size)
CX=$(( (W - CW) / 2 )) CY=60      # its top-left corner
STEP=110                          # how far each card behind peeks out
BACKDROP="#0d1320"                # dark navy, also the imv background
deck() { # deck <index>: draw the deck with names[index] in front
  local i=$1 k s j h w dy x y args
  args=(-size ${W}x${H} radial-gradient:"#1b2740-$BACKDROP" -gravity northwest)
  local right=$(( n / 2 )) left=$(( (n - 1) / 2 ))
  for k in 3 2 1; do
    for s in -1 1; do
      [ $s = 1 ] && [ $k -gt $right ] && continue
      [ $s = -1 ] && [ $k -gt $left ] && continue
      j=$(( ((i + s * k) % n + n) % n ))
      h=$(( CH * (92 - 6 * k) / 100 ))   # card height before tilting
      w=$(( CW * h / CH ))
      dy=$(( h / 9 ))                      # far edge shrinks by this, top and bottom
      local pw=$(( w * 55 / 100 ))         # width once turned away
      if [ $s = 1 ]; then                  # right side: far edge is the right one
        persp="0,0 0,0  $w,0 $pw,$dy  $w,$h $pw,$((h - dy))  0,$h 0,$h"
        x=$(( CX + CW + k * STEP - pw ))
      else                                 # left side: far edge is the left one
        persp="0,0 0,$dy  $w,0 $pw,0  $w,$h $pw,$h  0,$h 0,$((h - dy))"
        x=$(( CX - k * STEP ))
      fi
      y=$(( CY + (CH - h) / 2 ))
      args+=(\( "$cache/cards/${names[$j]}.png" -resize "${w}x${h}!" -modulate "$((88 - 14 * k))"
             -alpha set -virtual-pixel transparent -distort Perspective "$persp" \)
             -geometry "+$x+$y" -composite)
    done
  done
  local colors accent name
  colors=$("$scripts/theme-colors.sh" "${names[$i]}")
  accent=$(sed -n 's/^accent=//p' "$colors"); name=$(sed -n 's/^name=//p' "$colors")
  args+=(\( "$cache/cards/${names[$i]}.png" -bordercolor "$accent" -border 3
            \( +clone -background black -shadow 80x18+0+14 \) +swap -background none -layers merge +repage \)
         -geometry "+$((CX - 39))+$((CY - 25))" -composite
         -gravity south -font CaskaydiaMono-NF-Bold -pointsize 30 -fill "#e6e9ef" -annotate +0+20 "$name")
  magick "${args[@]}" "$cache/deck/$(printf '%02d' "$i")-${names[$i]}.png"
}

if [ $stale = 1 ]; then
  rm -f "$cache/deck/"*.png
  notify-send -t 1500 "Drawing theme previews…" 2>/dev/null
  jobs=$(nproc)
  for i in "${!names[@]}"; do
    deck "$i" &
    (( (i + 1) % jobs == 0 )) && wait
  done
  wait
  printf '%s' "$stamp" > "$cache/deck/.stamp"
fi

start=0
for i in "${!names[@]}"; do [ "${names[$i]}" = "$current" ] && start=$i; done

# imv, set up just for the picker (your own imv config is left alone).
cat > "$cache/imv.config" <<EOF
[options]
background = ${BACKDROP#\#}
width = $W
height = $H
scaling_mode = shrink
title_text = Theme picker
suppress_default_binds = true
loop_input = true

[binds]
<Left> = prev
h = prev
<Right> = next
l = next
<Return> = exec setsid -f "$scripts/theme-set.sh" "\$(basename "\$imv_current_file" .png | cut -d- -f2-)"; quit
q = quit
<Escape> = quit
EOF

imv_config="$cache/imv.config" imv -n "$((start + 1))" "$cache/deck/"*.png &
echo $! > "$pidfile"
wait
rm -f "$pidfile"
