#!/usr/bin/env bash
# Runs one Kane CLI check and records the verdict against the current UI changes, for the Stop hook to read.
#   scripts/kane-verify.sh "Go to http://localhost:5173 and sign up with a@b.test; verify 'Welcome, a@b.test' is shown"
set -u
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 2
obj=${1:?usage: kane-verify.sh "<objective starting with Go to <url> ...>"}
fp=$(.claude/hooks/done-gate.sh --hash); mkdir -p .kane
# Tag the run with the agent only when one is really driving (Claude Code sets CLAUDECODE=1 in its shell).
[ -z "${KANE_CLI_USER_AGENT:-}" ] && [ -n "${CLAUDECODE:-}" ] && export KANE_CLI_USER_AGENT=claude-code
out=$(kane-cli run "$obj" --agent --headless --timeout 180 2>&1); code=$?
end=$(printf '%s\n' "$out" | grep '"type":"run_end"' | tail -1)
if [ -z "$end" ]; then
  # No run_end means Kane never reached a verdict. kane-cli 0.10.17 exits 1 (not 2) when not signed in,
  # so the exit code alone would read as "the app is broken".
  status=setup_error; summary=$(printf '%s\n' "$out" | grep -v '^{' | tail -1)
  jq -n --arg f "$fp" --arg s "$status" --arg m "$summary" --argjson c "$code" '{fingerprint:$f,status:$s,exit_code:$c,summary:$m}' > .kane/verdict.json
else
  printf '%s' "$end" | jq --arg f "$fp" --argjson c "$code" '{fingerprint:$f,status,exit_code:$c,summary:(.one_liner // .summary),duration,credits:.credits_consumed,test_url}' > .kane/verdict.json
fi
jq -c . .kane/verdict.json
exit "$code"
