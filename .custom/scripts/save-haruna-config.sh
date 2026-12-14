#!/usr/bin/env bash
# rewrite haruna.conf.example from the live haruna.conf
# the keys dropped here change on every play, and a committed one records the
# path of whatever was watched last
set -euo pipefail

haruna_dir="${XDG_CONFIG_HOME:-$HOME/.config}/haruna"
live="$haruna_dir/haruna.conf"
example="$haruna_dir/haruna.conf.example"

if [ ! -f "$live" ]; then
  echo "save-haruna-config: no $live" >&2
  exit 1
fi

awk '
  function flush() {
    if (section != "" && body != "") {
      if (out != "") out = out "\n"
      out = out section body
    }
    section = ""
    body = ""
  }
  /^\[/ { flush(); section = $0 "\n"; next }
  /^[[:space:]]*$/ { next }
  /^(LastPlayedFile|Volume|PlaylistWidth)=/ { next }
  { body = body $0 "\n" }
  END { flush(); printf "%s", out }
' "$live" > "$example"

echo "wrote $example"
