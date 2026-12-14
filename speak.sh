#!/bin/zsh
# Reads a text file out loud in a Siri voice. Falls back to the Mac's default voice.
#
#   speak.sh <text-file>
#
# Pick the voice (ids from `swift render.swift --list`, comma-separated, first found wins):
#   SPEAK_VOICE env var, or the first line of voice.conf next to this script.
# Speed: SPEAK_RATE, 0.0 to 1.0 (default 0.52).
# Stop a reading: pkill -f speak.sh; killall afplay say
f="$1"
[[ -r "$f" ]] || { echo "usage: speak.sh <text-file>" >&2; exit 64; }
dir="${0:A:h}"
voices="${SPEAK_VOICE:-}"
[[ -z "$voices" && -r "$dir/voice.conf" ]] && voices="$(head -n 1 "$dir/voice.conf")"
rate="${SPEAK_RATE:-0.52}"
tmp="$(mktemp -t claude-speak)"
out="$tmp.caf"
if swift "$dir/render.swift" "$f" "$out" "$rate" "$voices" 2>/dev/null && [[ -s "$out" ]]; then
  afplay "$out"
else
  say -r 185 -f "$f"
fi
rm -f "$tmp" "$out"
