#!/usr/bin/env bash
# theme-preview.sh <theme-dir> <out.png>
# Draws one card for the theme picker: a miniature tiled desktop in the
# theme's colors over its wallpaper. Top bar; Neovim with a file tree (top
# left), a terminal with an eza listing (bottom left), btop (top right) and
# the Files app (bottom right), with the wallpaper showing in the gaps.
# All text is real text in the terminal font, colored with the theme's
# terminal palette and btop colors (the same ones the real apps get).
set -euo pipefail
dir=$1 out=$2
W=960 H=600
MONO="CaskaydiaMono Nerd Font Mono 7"

declare -A c
while IFS='=' read -r k v; do [[ $k =~ ^[a-z_]+$ ]] && c[$k]=$v; done < "$dir/colors"
IFS=: read -ra p <<<"${c[palette]}"
name=$(basename "$dir")
fgb=${c[fg_bright]:-${c[fg]}}

wall=$(find -L "$dir/backgrounds" "$HOME/.local/share/omarchy/themes/$name/backgrounds" -maxdepth 1 -type f \
  \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" \) 2>/dev/null | sort | head -1 || true)

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
if [ -n "$wall" ]; then
  args=("$wall" -resize "${W}x${H}^" -gravity center -extent "${W}x${H}" +repage)
else
  args=(-size "${W}x${H}" "xc:${c[bg]}")
fi
args+=(-gravity northwest)

# --- drawing helpers ---------------------------------------------------------
s()   { printf '<span foreground="%s">%s</span>' "$1" "$2"; }               # colored
sb()  { printf '<span foreground="%s" weight="bold">%s</span>' "$1" "$2"; }  # bold
hl()  { printf '<span background="%s">%s</span>' "$1" "$2"; }               # highlighted
rep() { local o="" j; for ((j = 0; j < $2; j++)); do o+=$1; done; printf '%s' "$o"; }
rect()  { args+=(-fill "$5" -stroke none -draw "roundrectangle $1,$2 $(($1 + $3 - 1)),$(($2 + $4 - 1)) ${6:-0},${6:-0}"); }
frame() { args+=(-fill none -stroke "$5" -strokewidth 1 -draw "roundrectangle $1.5,$2.5 $(($1 + $3 - 1)).5,$(($2 + $4 - 1)).5 3,3" -stroke none); }
# window x y w h bg [focused]: a Hyprland window with its border
window() {
  local b=${c[muted]}; [ -n "${6:-}" ] && b=${c[accent]}
  args+=(-fill "$5" -stroke "$b" -strokewidth 2 -draw "roundrectangle $1,$2 $(($1 + $3 - 1)),$(($2 + $4 - 1)) 6,6" -stroke none)
}
n=0
# text x y w h font markup: pango text, clipped to w x h
text() {
  n=$((n + 1))
  printf '<span font="%s" foreground="%s">%s</span>' "$5" "${c[fg]}" "$6" > "$tmp/$n.pango"
  args+=(\( +gravity -define pango:align=left -background none "pango:@$tmp/$n.pango"
            -gravity northwest -background none -extent "${3}x${4}" +repage \)
         -gravity northwest -geometry "+$1+$2" -composite)
}

# Nerd Font glyphs
I_DIR=$'' I_DIRO=$'' I_LUA=$'' I_NIX=$'' I_MD=$''
I_LOCK=$'' I_SH=$'' I_GIT=$'' I_WIFI=$'' I_VOL=$'' I_BAT=$''
I_HOME=$'' I_CLOCK=$'' I_STAR=$'' I_NET=$'\uf0e8' I_TRASH=$'' I_DL=$''
I_DOC=$'' I_SEARCH=$'' I_MENU=$'' I_LEFT=$'' I_RIGHT=$''
I_MUSIC=$'' I_PIC=$'' I_SHARE=$'' I_VID=$'' I_DESK=$'' I_TPL=$''

# --- layout (Hyprland gaps: 8 outside, 6 between) ---------------------------
BAR=24
LX=8 LW=462 RX=476 RW=476
ET=$((BAR + 6)) EH=342  TT=$((ET + EH + 6)) TH=$((H - 8 - ET - EH - 6))
BT=$ET BH=330           FT=$((BT + BH + 6)) FH=$((H - 8 - BT - BH - 6))
m=${c[muted]}

# --- top bar -----------------------------------------------------------------
rect 0 0 $W $BAR "${c[bg]}"
ws=""; for i in 1 2 3 4 5; do
  if [ $i = 1 ]; then ws+="$(sb "${c[accent]}" "$i")  "; else ws+="$(s "$m" "$i")  "; fi
done
text 12 5 200 16 "$MONO" "$ws"
text $((W / 2 - 40)) 5 120 16 "CaskaydiaMono Nerd Font Mono Bold 7" "$(s "$fgb" "Friday 12:44")"
text $((W - 90)) 5 90 16 "$MONO" "$(s "${c[fg]}" "$I_WIFI  $I_VOL  $I_BAT  87%")"

# --- Neovim (focused) ---------------------------------------------------------
window $LX $ET $LW $EH "${c[bg]}" focused
rect $((LX + 2)) $((ET + 2)) 132 $((EH - 4)) "${c[surface]}" 5   # file tree
d=${p[4]}
tree="$(sb "$d" "$I_DIRO nixos-config")
 $(s "$d" "$I_DIRO dotfiles")
   $(s "$d" "$I_DIRO hypr")
     $(s "$d" "$I_DIR scripts")
     $(s "${p[4]}" "$I_LUA") bindings.lua
     $(s "${p[4]}" "$I_LUA") hyprland.lua
   $(s "$d" "$I_DIR omarchy")
   $(s "$d" "$I_DIR wayle")
 $(s "$d" "$I_DIR home")
 $(s "$d" "$I_DIR hosts")
 $(s "$d" "$I_DIRO modules")
   $(s "${p[6]}" "$I_NIX") common.nix
$(hl "${c[bg]}" "   $(s "${p[6]}" "$I_NIX") $(sb "$fgb" "desktop.nix")    ")
 $(s "$m" "$I_LOCK") flake.lock
 $(s "${p[6]}" "$I_NIX") flake.nix
 $(s "${p[3]}" "$I_MD") README.md"
text $((LX + 8)) $((ET + 8)) 124 $((EH - 16)) "$MONO" "$tree"
tabs="$(hl "${c[bg]}" " $(s "${p[6]}" "$I_NIX") $(s "$fgb" "desktop.nix") $(s "${p[1]}" "✕") ")$(s "$m" "  $I_LUA hyprland.lua  ✕ ")"
text $((LX + 138)) $((ET + 5)) $((LW - 142)) 14 "$MONO" "$tabs"
# code, with line numbers and the cursor line highlighted
k=${p[5]} str=${p[2]} v=${p[6]} f=${p[4]} cm=${p[8]} num=${c[orange]}
code=(
"$(s "$cm" "# Desktop packages and services.")"
"{ $(s "$v" "pkgs"), $(s "$v" "lib"), ... }:"
""
"$(sb "$k" "let")"
"  $(s "$v" "launcher") = $(s "$str" '"wofi --show drun"');"
"  $(s "$v" "gaps") = { $(s "$v" "inner") = $(s "$num" "6"); $(s "$v" "outer") = $(s "$num" "8"); };"
"$(sb "$k" "in")"
"{"
"  $(s "$f" "programs").$(s "$f" "hyprland").$(s "$v" "enable") = $(s "$num" "true");"
""
"  $(s "$f" "services").$(s "$f" "greetd") = {"
"    $(s "$v" "enable") = $(s "$num" "true");"
"    $(s "$v" "settings").$(s "$v" "default_session").$(s "$v" "command") ="
"      $(s "$str" '"${pkgs.tuigreet}/bin/tuigreet --cmd Hyprland"');"
"  };"
""
"  $(s "$f" "environment").$(s "$v" "systemPackages") = $(sb "$k" "with") $(s "$v" "pkgs"); ["
"    $(s "$fgb" "wofi")      $(s "$cm" "# launcher and menus")"
"    $(s "$fgb" "wayle")     $(s "$cm" "# top bar")"
"    $(s "$fgb" "swaybg")    $(s "$cm" "# background")"
"    $(s "$fgb" "hyprlock")  $(s "$cm" "# lock screen")"
"    $(s "$fgb" "btop")      $(s "$cm" "# activity monitor")"
"  ];"
"}"
)
cur=17 lines=""
for i in "${!code[@]}"; do
  ln=$((i + 1))
  if [ $ln = $cur ]; then
    lines+="$(hl "${c[surface]}" "$(sb "${c[yellow]}" "$(printf '%3d' $ln)") ${code[$i]}$(rep ' ' 30)")"$'\n'
  else
    lines+="$(s "$m" "$(printf '%3d' $ln)") ${code[$i]}"$'\n'
  fi
done
text $((LX + 138)) $((ET + 24)) $((LW - 144)) $((EH - 46)) "$MONO" "${lines%$'\n'}"
status="$(hl "${c[accent]}" "$(sb "${c[bg]}" " NORMAL ")")$(hl "${c[surface]}" " $I_GIT main ")  desktop.nix$(rep ' ' 11)$(s "$m" "utf-8  nix ")$(hl "${c[surface]}" " 70% ")$(hl "${c[accent]}" "$(sb "${c[bg]}" " 17:5 ")")"
text $((LX + 138)) $((ET + EH - 18)) $((LW - 142)) 14 "$MONO" "$status"

# --- terminal: eza listing --------------------------------------------------
window $LX $TT $LW $TH "${c[bg]}"
pr="$(sb "${p[4]}" "~/nixos-config") $(s "${p[5]}" "$I_GIT main") $(sb "${p[2]}" "❯")"
perm() { # colored permission string
  local out="" ch i
  for ((i = 0; i < ${#1}; i++)); do
    ch=${1:i:1}
    case $ch in d) out+=$(sb "${p[4]}" d);; r) out+=$(s "${p[3]}" r);; w) out+=$(s "${p[1]}" w);;
                x) out+=$(s "${p[2]}" x);; *) out+=$(s "$m" "$ch");; esac
  done
  printf '%s' "$out"
}
entry() { # perms size name icon icon-color [dir]
  local nm; if [ -n "${6:-}" ]; then nm=$(sb "${p[4]}" "$4 $3"); else nm="$(s "$5" "$4") $3"; fi
  printf '%s %s %s %s %s' "$(perm "$1")" "$(s "${p[2]}" "$(printf '%5s' "$2")")" "$(s "${p[3]}" e)" "$(s "${p[4]}" "21 Dec 12:40")" "$nm"
}
term="$pr eza -l --icons
$(entry drwxr-xr-x - dotfiles "$I_DIR" "" 1)
$(entry drwxr-xr-x - home "$I_DIR" "" 1)
$(entry drwxr-xr-x - hosts "$I_DIR" "" 1)
$(entry drwxr-xr-x - modules "$I_DIR" "" 1)
$(entry .rw-r--r-- 6.1k flake.lock "$I_LOCK" "$m")
$(entry .rw-r--r-- 1.4k flake.nix "$I_NIX" "${p[6]}")
$(entry .rw-r--r-- 2.2k README.md "$I_MD" "${p[3]}")
$(entry .rwxr-xr-x 412 rebuild.sh "$I_SH" "${p[2]}")
$pr <span background=\"$fgb\"> </span>"
text $((LX + 10)) $((TT + 8)) $((LW - 20)) $((TH - 14)) "$MONO" "$term"

# --- btop ----------------------------------------------------------------------
window $RX $BT $RW $BH "${c[bg]}"
bx=$((RX + 6)) bw=$((RW - 12))
CPU_H=128 MEM_W=176 MEM_H=104
frame $bx $((BT + 6)) $bw $CPU_H "$m"                                             # cpu
frame $bx $((BT + 10 + CPU_H)) $MEM_W $MEM_H "$m"                                 # mem
frame $bx $((BT + 14 + CPU_H + MEM_H)) $MEM_W $((BH - 20 - CPU_H - MEM_H)) "$m"   # net
frame $((bx + MEM_W + 4)) $((BT + 10 + CPU_H)) $((bw - MEM_W - 4)) $((BH - 16 - CPU_H)) "$m"  # proc
tag() { text "$1" "$2" 160 12 "$MONO" "$(hl "${c[bg]}" " $(sb "$fgb" "$3") ")"; }
tag $((bx + 8)) $((BT + 1)) "cpu"
tag $((bx + 8)) $((BT + 5 + CPU_H)) "mem"
tag $((bx + 8)) $((BT + 9 + CPU_H + MEM_H)) "net"
tag $((bx + MEM_W + 12)) $((BT + 5 + CPU_H)) "proc"
text $((bx + bw - 62)) $((BT + 1)) 60 12 "$MONO" "$(hl "${c[bg]}" " $(sb "$fgb" "12:44:34") ")"
# cpu graph: columns of block characters, green at the bottom to red at the top
bars=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █) seed=7 graph="" heights=()
for ((i = 0; i < 44; i++)); do seed=$(( (seed * 1103 + 12345) % 9973 )); heights+=($(( 3 + seed % 22 + (i % 9 == 0 ? 10 : 0) ))); done
for r in 4 3 2 1 0; do
  col=${c[green]}; [ $r -ge 2 ] && col=${c[yellow]}; [ $r -ge 4 ] && col=${c[red]}
  ln=""
  for hgt in "${heights[@]}"; do
    lvl=$(( hgt - r * 8 ))   # height in eighths within this row
    if [ $lvl -ge 8 ]; then ln+=█; elif [ $lvl -gt 0 ]; then ln+=${bars[$((lvl - 1))]}; else ln+=" "; fi
  done
  graph+="$(s "$col" "$ln")"$'\n'
done
text $((bx + 8)) $((BT + 20)) 250 $((CPU_H - 36)) "CaskaydiaMono Nerd Font Mono 8" "${graph%$'\n'}"
text $((bx + 8)) $((BT + CPU_H - 14)) 200 12 "$MONO" "$(s "$m" "up 3d 15:28")"
meter() { printf '%s%s' "$(s "$2" "$(rep ■ $1)")" "$(s "${c[surface]}" "$(rep ■ $((10 - $1)))")"; }
cores="$(sb "${c[accent]}" "CPU") $(meter 3 "${c[green]}")  $(s "$fgb" "23%")  $(s "${c[green]}" "52°C")"$'\n'
pct=(12 31 8 64 19 5 41 27)
for i in 0 2 4 6; do
  a=${pct[$i]} b=${pct[$((i + 1))]}
  ca=${c[green]}; [ $a -gt 40 ] && ca=${c[yellow]}
  cb=${c[green]}; [ $b -gt 40 ] && cb=${c[yellow]}
  cores+="$(s "$m" "C$i") $(s "$ca" "$(rep ▪ $((a / 10 + 1)))$(rep ' ' $((8 - a / 10)))") $(s "$fgb" "$(printf '%3d%%' $a)")  $(s "$m" "C$((i + 1))") $(s "$cb" "$(rep ▪ $((b / 10 + 1)))$(rep ' ' $((8 - b / 10)))") $(s "$fgb" "$(printf '%3d%%' $b)")"$'\n'
done
cores+="$(s "$m" "Load avg: 0.93 0.74 0.61")"
frame $((bx + bw - 206)) $((BT + 16)) 198 $((CPU_H - 18)) "$m"
text $((bx + bw - 198)) $((BT + 22)) 190 $((CPU_H - 26)) "$MONO" "$cores"
mem="Total:       $(s "$fgb" "31.2 GiB")
Used:   $(meter 4 "${c[magenta]}") $(s "$fgb" "12.4G")
Avail:  $(meter 6 "${c[yellow]}") $(s "$fgb" "18.8G")
Cached: $(meter 3 "${c[cyan]}") $(s "$fgb" "9.1G")
Free:   $(meter 3 "${c[green]}") $(s "$fgb" "9.7G")
$(s "$m" "root")    $(meter 5 "${c[accent]}") $(s "$fgb" "48%")"
text $((bx + 8)) $((BT + CPU_H + 22)) $((MEM_W - 12)) $((MEM_H - 16)) "$MONO" "$mem"
net="$(s "${c[accent]}" "▼") $(s "$fgb" "10.8 KiB/s") $(s "$m" "(87 Kbps)")
$(s "${c[accent]}" "▼") Total: $(s "$fgb" "1.2 GiB")
$(s "${c[green]}" "▲") $(s "$fgb" "2.75 KiB/s") $(s "$m" "(22 Kbps)")
$(s "${c[green]}" "▲") Total: $(s "$fgb" "84 MiB")"
text $((bx + 8)) $((BT + CPU_H + MEM_H + 26)) $((MEM_W - 12)) 70 "$MONO" "$net"
procs="$(sb "$fgb" "  Pid Program       Mem   Cpu%")"$'\n'
i=0
while read -r pid prog mm cpu; do
  if [ $i = 1 ]; then
    procs+="$(hl "${c[surface]}" "$(s "${c[accent]}" "$(printf '%5s %-11s %5s %6s   ' "$pid" "$prog" "$mm" "$cpu")")")"$'\n'
  else
    procs+="$(printf '%5s' "$pid") $(s "${c[cyan]}" "$(printf '%-11s' "$prog")") $(s "$fgb" "$(printf '%5s' "$mm")") $(s "${c[green]}" "$(printf '%6s' "$cpu")")"$'\n'
  fi
  i=$((i + 1))
done <<'EOF'
1644 terminator 412M 4.2
2210 chrome 1.1G 3.8
1093 Hyprland 288M 2.1
1311 wayle 96M 0.9
2502 code 742M 0.7
2290 nvim 54M 0.3
998 pipewire 22M 0.2
1405 swaybg 18M 0.0
1872 btop 9M 0.0
1120 hypridle 6M 0.0
EOF
text $((bx + MEM_W + 12)) $((BT + CPU_H + 22)) $((bw - MEM_W - 20)) $((BH - CPU_H - 30)) "$MONO" "${procs%$'\n'}"

# --- Files (GTK, Adwaita dark like your other GTK apps) ---------------------
window $RX $FT $RW $FH "#1e1e1e"
SW=112 WF="DejaVu Sans 7"
rect $((RX + 2)) $((FT + 2)) $SW $((FH - 4)) "#2e2e32" 5
rect $((RX + 2 + SW)) $((FT + 2)) $((RW - SW - 4)) 26 "#242428"
text $((RX + 10)) $((FT + 8)) $((SW - 12)) 14 "$WF" "$(s "#ffffff" "$I_SEARCH       <b>Files</b>        $I_MENU")"
side=""
for item in "$I_HOME  Home" "$I_CLOCK  Recent" "$I_STAR  Starred" "$I_NET  Network" "$I_TRASH  Trash" "" "$I_DL  Downloads" "$I_DOC  Documents" "$I_PIC  Pictures"; do
  side+="$item"$'\n'
done
rect $((RX + 6)) $((FT + 30)) $((SW - 8)) 17 "#ffffff1f" 4
text $((RX + 12)) $((FT + 33)) $((SW - 16)) $((FH - 40)) "DejaVu Sans 7" "$(s "#ffffffdd" "${side%$'\n'}")"
text $((RX + SW + 12)) $((FT + 9)) 200 14 "$WF" "$(s "#ffffffaa" "$I_LEFT   $I_RIGHT")    $(s "#ffffff" "$I_HOME  <b>Home</b>")"
# folders: Adwaita-style blue folders with a symbol on the front
fx0=$((RX + SW + 22)) fy0=$((FT + 40))
labels=(Desktop Documents Downloads Music Pictures Public Templates Videos)
glyphs=("$I_DESK" "$I_DOC" "$I_DL" "$I_MUSIC" "$I_PIC" "$I_SHARE" "$I_TPL" "$I_VID")
for i in "${!labels[@]}"; do
  x=$((fx0 + (i % 4) * 86)) y=$((fy0 + (i / 4) * 88))
  rect $((x + 4)) $y 22 10 "#1a5fb4" 3
  rect $((x + 4)) $((y + 4)) 52 38 "#3584e4" 4
  rect $((x + 4)) $((y + 9)) 52 33 "#62a0ea" 4
  text $((x + 22)) $((y + 16)) 20 20 "CaskaydiaMono Nerd Font Mono 10" "$(s "#1c4f9a" "${glyphs[$i]}")"
  lw=$(( ${#labels[$i]} * 5 ))
  text $((x + 30 - lw / 2)) $((y + 48)) 80 14 "$WF" "$(s "#ffffff" "${labels[$i]}")"
done

# --- rounded card corners --------------------------------------------------
args+=(\( -size "${W}x${H}" xc:none -fill white -draw "roundrectangle 0,0 $((W - 1)),$((H - 1)) 6,6" \)
       -alpha set -compose DstIn -composite)
magick "${args[@]}" "$out"
