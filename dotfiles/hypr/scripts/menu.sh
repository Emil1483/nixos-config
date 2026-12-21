#!/usr/bin/env bash
# SUPER + ALT + SPACE: main menu. SUPER + ESCAPE: "menu.sh system".
# Icons are Nerd Font glyphs, written as \u escapes.
p=$(pidof rofi) && { kill $p; exit 0; }  # pidof is ~10x faster than pkill
d="$HOME/.config/hypr/scripts"
pick() { local p=$1; shift; printf '%s\n' "$@" | rofi -dmenu -i -p "$p" -theme-str "window { width: 360px; } listview { lines: $#; }"; }

system_menu() {
  case $(pick System \
      $'  Lock' $'\U000f04b2  Suspend' $'\U000f0343  Log out' \
      $'\U000f0709  Restart' $'\U000f0425  Shut down') in
    *Lock)        hyprlock ;;
    *Suspend)     systemctl suspend ;;
    *"Log out")   hyprctl dispatch 'hl.dsp.exit()' ;;
    *Restart)     systemctl reboot ;;
    *"Shut down") systemctl poweroff ;;
  esac
}

[ "$1" = system ] && { system_menu; exit; }

case $(pick Go \
    $'\U000f003b  Apps' $'  Keybindings' $'  Clipboard' \
    $'  Capture' $'\U0000f53f  Theme' $'\U000f0521  Toggle' $'  System') in
  *Apps)        rofi -show drun ;;
  *Keybindings) "$d/keybindings.sh" ;;
  *Clipboard)   cliphist list | rofi -dmenu -p Clipboard -display-columns 2 | cliphist decode | wl-copy ;;
  *Capture)
    case $(pick Capture \
        $'\U000f0a6d  Screenshot region' $'  Screenshot window' \
        $'\U000f0379  Screenshot display' $'\U000f0ec2  Screen recording' $'  Color picker') in
      *region)       "$d/screenshot.sh" region ;;
      *window)       "$d/screenshot.sh" window ;;
      *display)      "$d/screenshot.sh" output ;;
      *recording)    "$d/screenrecord.sh" ;;
      *picker)       hyprpicker -a ;;
    esac ;;
  *Toggle)
    case $(pick Toggle \
        $'\U000f0594  Nightlight' $'\U000f0faa  Idle locking' \
        $'\U000f035c  Top bar' $'\U000f009b  Do not disturb') in
      *Nightlight)       "$d/toggle.sh" hyprsunset ;;
      *"Idle locking")   "$d/toggle.sh" hypridle ;;
      *"Top bar")        wayle panel toggle ;;
      *"Do not disturb") wayle notify dnd ;;
    esac ;;
  *Theme)       "$d/theme-menu.sh" ;;
  *System) system_menu ;;
esac
