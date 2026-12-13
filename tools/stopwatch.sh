#!/usr/bin/env bash
# Funnel stopwatch for a recorded first-run walk of Kane CLI.
# Run it in a second terminal pane BEFORE you paste the install command.
# It watches the machine and stamps each funnel stage the moment it becomes true,
# so the numbers come from the machine, not from scrubbing the video afterwards.
#
#   tools/stopwatch.sh human-npm        # label for the journey
#   tools/stopwatch.sh agent-claude
#
# While it runs:  Enter            = start the clock (first press only)
#                 i <note> Enter   = "I had to step in" (counted for agent journeys)
#                 <note> Enter     = manual lap (e.g. "verdict on screen", "tui opened")
#                 q Enter          = stop and print the table
#
# Stages stamped automatically:
#   installed       kane-cli --version exits 0            -> TTI
#   skill           ~/.claude|.agents|.gemini skills/kane-cli/SKILL.md exists
#   authenticated   kane-cli whoami exits 0               -> TTA (measured from installed)
#   run_started     a `kane-cli run|testmd|testrun` process appears   -> TTFR
#   run_ended       that process is gone                  -> FTR (first verdict)
# ponytail: a run typed inside `kane-cli --tui` starts no new process, so mark it by hand.
set -u
label=${1:-walk}
out_dir="$(cd "$(dirname "$0")/.." && pwd)/evidence/timings"; mkdir -p "$out_dir"
out="$out_dir/${label}-$(date +%Y%m%d-%H%M%S).tsv"
now() { perl -MTime::HiRes=time -e 'printf "%.1f", time'; }
t0=""; steps_in=0
declare -a seen=()
has() { local s; for s in ${seen[@]+"${seen[@]}"}; do [ "$s" = "$1" ] && return 0; done; return 1; }
stamp() { # stamp <event> [note]
  local t; t=$(now); local rel; rel=$(printf '%.1f' "$(echo "$t - $t0" | bc)")
  printf '%s\t%s\t%s\t%s\n' "$1" "$rel" "$(date +%H:%M:%S)" "${2:-}" | tee -a "$out"
  seen+=("$1")
}
running() { pgrep -f 'kane-cli.* (run|testmd|testrun)( |$)' >/dev/null 2>&1; }

echo "Journey: $label"
echo "Machine: $(sw_vers -productName 2>/dev/null || uname -s) $(sw_vers -productVersion 2>/dev/null) $(uname -m), node $(node -v 2>/dev/null || echo none)"
if command -v kane-cli >/dev/null 2>&1 || [ -d "$HOME/.testmuai" ]; then
  echo "WARNING: kane-cli or ~/.testmuai already exists. This is not a never-installed machine."
fi
printf 'Press Enter at the moment you paste the install command (or hand the prompt to the agent)... '
read -r _
t0=$(now)
printf 'event\tseconds\tclock\tnote\n' | tee "$out"
stamp start "$label"

while :; do
  if ! has installed && command -v kane-cli >/dev/null 2>&1 && kane-cli --version >/dev/null 2>&1; then
    stamp installed "$(kane-cli --version 2>/dev/null | head -1)"
  fi
  if ! has skill; then
    for d in "$HOME/.claude" "$HOME/.agents" "$HOME/.gemini"; do
      [ -f "$d/skills/kane-cli/SKILL.md" ] && { stamp skill "$d"; break; }
    done
  fi
  if has installed && ! has authenticated && kane-cli whoami >/dev/null 2>&1; then
    stamp authenticated
  fi
  if ! has run_started && running; then stamp run_started; fi
  if has run_started && ! has run_ended && ! running; then stamp run_ended "check exit code / verdict on screen"; fi
  # the 1 s read is also the poll interval
  if read -r -t 1 line; then
    case "$line" in
      q) break ;;
      i|i\ *) steps_in=$((steps_in + 1)); stamp step_in "${line#i }" ;;
      "") : ;;
      *) stamp lap "$line" ;;
    esac
  fi
done

echo; echo "Saved: $out"
get() { awk -F'\t' -v e="$1" '$1==e {print $2; exit}' "$out"; }
i=$(get installed); a=$(get authenticated); r=$(get run_started); e=$(get run_ended)
echo "TTI  (install pasted -> version check passes): ${i:-n/a} s"
[ -n "$i" ] && [ -n "$a" ] && echo "TTA  (installed -> login confirmed):           $(echo "$a - $i" | bc) s"
echo "TTFR (start -> first run started):            ${r:-n/a} s"
echo "FTR  (start -> first verdict):                ${e:-n/a} s"
echo "Times I had to step in:                       $steps_in"
