#!/usr/bin/env bash
# Self-check for the done-gate, with a fake kane-cli (no account, no browser).
# Covers: no UI change -> allow; change without verdict -> block; pass -> allow;
# new edit -> block again; fail -> block; not signed in (exit 1, no run_end) -> allow but flagged unverified;
# checker not installed -> block once with the setup command, then allow.
set -eu
src=$(cd "$(dirname "$0")/.." && pwd); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp -R "$src"/. "$T/repo"; cd "$T/repo"; rm -rf .git .kane; git init -q; git add -A; git -c user.name=t -c user.email=t@t commit -qm init
mkdir "$T/bin"; cat > "$T/bin/kane-cli" <<'F'
#!/bin/sh
case "${FAKE:-pass}" in
  pass) echo '{"type":"run_end","status":"passed","one_liner":"Welcome shown","duration":41,"credits_consumed":12,"test_url":"https://example.test/t/1"}'; exit 0 ;;
  fail) echo '{"type":"run_end","status":"failed","one_liner":"Nothing happened after click","duration":38,"credits_consumed":11,"test_url":"https://example.test/t/2"}'; exit 1 ;;
  unauth) echo '{"type":"stream_start"}'; echo 'Not authenticated. Run: kane-cli login --oauth'; exit 1 ;;
esac
F
chmod +x "$T/bin/kane-cli"; export PATH="$T/bin:$PATH" CLAUDE_PROJECT_DIR="$T/repo"
gate() { echo '{"hook_event_name":"Stop","stop_hook_active":false}' | .claude/hooks/done-gate.sh 2>"$T/err"; }
is() { [ "$2" = "$3" ] && echo "ok   $1" || { echo "FAIL $1: expected [$3] got [$2]"; exit 1; }; }
blocked() { local o; o=$(gate); [ -z "$o" ] && echo allow || echo "$o" | jq -r .decision; }

is "no UI change allows"            "$(blocked)" allow
sed -i.bak 's/Sign up</Create account</' app/index.html && rm app/index.html.bak
is "UI change without verdict blocks" "$(blocked)" block
FAKE=fail scripts/kane-verify.sh "Go to http://localhost:5173 and sign up" >/dev/null || true
is "failed verdict still blocks"    "$(blocked)" block
FAKE=pass scripts/kane-verify.sh "Go to http://localhost:5173 and sign up" >/dev/null
is "passing verdict allows"         "$(blocked)" allow
echo "// touched" >> app/app.js
is "a later edit blocks again"      "$(blocked)" block
FAKE=unauth scripts/kane-verify.sh "Go to http://localhost:5173 and sign up" >/dev/null || true
is "not signed in is a setup error" "$(jq -r .status .kane/verdict.json)" setup_error
is "setup error allows"             "$(blocked)" allow
grep -q UNVERIFIED "$T/err" && echo "ok   and says UNVERIFIED on stderr" || { echo "FAIL no UNVERIFIED warning"; exit 1; }
mv "$T/bin/kane-cli" "$T/bin/kane-cli.off"
# Also hide a real kane-cli installed on this machine.
PATH=$(printf '%s\n' "$PATH" | tr ':' '\n' | while read -r d; do [ -x "$d/kane-cli" ] || echo "$d"; done | paste -sd: -); hash -r
is "checker missing: told how to set up" "$(gate | jq -r .reason | grep -c 'npx -y @testmuai/kane-setup --ref ref.done-gate')" 1
is "checker missing, second try: allows" "$(echo '{"stop_hook_active":true}' | .claude/hooks/done-gate.sh 2>/dev/null | wc -c | tr -d ' ')" 0
echo "PASS"
