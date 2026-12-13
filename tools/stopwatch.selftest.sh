#!/usr/bin/env bash
# Self-check for stopwatch.sh: fakes an install, a login and a 3 s run, asserts every stage is stamped in order.
# Run it as a file (bash tools/stopwatch.selftest.sh): pasted inline, the shell's own command line matches the run detector.
set -eu
here=$(cd "$(dirname "$0")" && pwd); T=$(mktemp -d); mkdir -p "$T/bin" "$T/home"
# Hide a real kane-cli installed on this machine, so only the fake one is seen.
PATH=$(printf '%s\n' "$PATH" | tr ':' '\n' | while read -r d; do [ -x "$d/kane-cli" ] || echo "$d"; done | paste -sd: -)
( sleep 2
  printf '#!/bin/sh\n[ "$1" = whoami ] && { [ -f %s/auth ] || exit 2; }\necho 0.0.0-fake\n' "$T" > "$T/bin/kane-cli"; chmod +x "$T/bin/kane-cli"
  sleep 2; touch "$T/auth"; sleep 2
  bash -c 'exec -a "$0" sleep 3' "kane-cli run fake" ) &
out=$( ( echo; sleep 12; echo "i fixed chrome"; sleep 1; echo q ) | HOME="$T/home" PATH="$T/bin:$PATH" "$here/stopwatch.sh" selftest )
rm -f "$here"/../evidence/timings/selftest-*.tsv; rm -rf "$T"
order=$(echo "$out" | awk -F'\t' 'NF>=3 && $1 ~ /^[a-z_]+$/ && $1!="event" {printf "%s ", $1}')
[ "$order" = "start installed authenticated run_started run_ended step_in " ] || { echo "FAIL: got [$order]"; echo "$out"; exit 1; }
echo "$out" | grep -q 'Times I had to step in: *1' || { echo "FAIL: step-in count"; exit 1; }
echo "PASS: $order"
