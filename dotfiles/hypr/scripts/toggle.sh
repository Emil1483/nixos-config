#!/usr/bin/env bash
# Start a background daemon if it isn't running, stop it if it is.
case "$1" in
  hypridle)   name=hypridle;   start=(hypridle);              label="Idle locking" ;;
  hyprsunset) name=hyprsunset; start=(hyprsunset -t 4000);    label="Nightlight" ;;
  *) echo "usage: $0 hypridle|hyprsunset" >&2; exit 1 ;;
esac
if pkill "$name"; then
  notify-send -t 1500 "$label off"
else
  setsid -f "${start[@]}" >/dev/null 2>&1
  notify-send -t 1500 "$label on"
fi
