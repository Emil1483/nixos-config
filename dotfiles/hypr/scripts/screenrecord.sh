#!/usr/bin/env bash
# ALT + PRINT: start recording a region; press again to stop.
if pkill -INT wf-recorder; then
  notify-send -t 2000 "Screen recording saved"
  exit
fi
dir="${XDG_VIDEOS_DIR:-$HOME/Videos}"; mkdir -p "$dir"
geom=$(slurp) || exit 1
setsid -f wf-recorder -g "$geom" -f "$dir/recording-$(date +%Y-%m-%d_%H-%M-%S).mp4" >/dev/null 2>&1
notify-send -t 1500 "Recording… press ALT + PRINT to stop"
