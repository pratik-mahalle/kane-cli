#!/usr/bin/env bash
# Claude Code Stop hook: the agent may not end its turn while UI files have changed
# and there is no passing Kane CLI verdict for exactly those changes.
#   done-gate.sh          (Stop hook; reads the hook JSON on stdin)
#   done-gate.sh --hash   (prints the fingerprint of the current UI changes; empty = none)
set -u
cd "${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}" || exit 0
ui_files() { git ls-files -m -o --exclude-standard -- '*.html' '*.css' '*.js' '*.jsx' '*.ts' '*.tsx' '*.vue' '*.svelte' 2>/dev/null | grep -v '^\.kane/' | sort; }
fingerprint() { local f; f=$(ui_files); [ -z "$f" ] && return; { echo "$f"; echo "$f" | xargs cat 2>/dev/null; } | shasum | cut -c1-16; }
if [ "${1:-}" = "--hash" ]; then fingerprint; exit 0; fi

input=$(cat)
now=$(fingerprint); [ -z "$now" ] && exit 0        # no UI change, nothing to prove
if ! command -v kane-cli >/dev/null 2>&1; then
  # A teammate who cloned the repo without the checker: say how to get it, once, then let the turn end.
  [ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false' 2>/dev/null)" = true ] && { echo "done-gate: kane-cli is not installed. Letting the turn end UNVERIFIED." >&2; exit 0; }
  jq -n --arg r "This repo checks UI changes with Kane CLI and it is not installed here. Tell the user, in these words: this change is UNVERIFIED; to set up the checker run  npx -y @testmuai/kane-setup --ref ${DONE_GATE_REF:-ref.done-gate}  and sign in. Then end your turn." '{decision:"block", reason:$r}'
  exit 0
fi
v=.kane/verdict.json
if [ -f "$v" ] && [ "$(jq -r .fingerprint "$v")" = "$now" ]; then
  case "$(jq -r .status "$v")" in
    passed) exit 0 ;;
    # Never block on something the agent cannot fix by itself (not signed in, no Chrome, no credits).
    setup_error) echo "done-gate: Kane CLI could not run ($(jq -r .summary "$v")). Letting the turn end UNVERIFIED." >&2; exit 0 ;;
  esac
fi
files=$(ui_files | tr '\n' ' ')
jq -n --arg r "You changed UI files ($files) and there is no passing Kane CLI verdict for this exact change. \
Run: scripts/kane-verify.sh \"Go to <the local URL> and <the flow a user would do with this change, ending in what must be true>\". \
If it fails, read the summary, fix the app, and run it again. Do not report the change as done until it passes; then include the verdict line and test_url in your reply." \
  '{decision:"block", reason:$r}'
