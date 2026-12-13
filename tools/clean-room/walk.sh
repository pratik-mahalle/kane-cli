#!/usr/bin/env bash
# Clean-room walk: runs INSIDE a fresh container that has never had Kane CLI.
# Prints one "T <label> <seconds>" line per timed step so run-all.sh can tabulate.
# Usage: walk.sh <npm|script|npx|setup|setup-noref|skill|pnpm|yarn|bun|unauth|edge|tty|setup-login>
set -u
export DO_NOT_TRACK=1 CI="" NO_COLOR=1
now() { date +%s.%N; }
t() { # t <label> <cmd...>  -> runs cmd, prints output, then elapsed + exit code
  local label=$1; shift; local s e rc
  echo "\$ $*"; s=$(now); "$@" 2>&1; rc=$?; e=$(now)
  printf 'T %s %.1f exit=%s\n' "$label" "$(echo "$e - $s" | bc)" "$rc"
}
command -v bc >/dev/null || { apt-get update -qq >/dev/null 2>&1; apt-get install -y -qq bc >/dev/null 2>&1 || apk add -q bc; }
echo "ENV $(uname -sm) node=$(node -v 2>/dev/null) npm=$(npm -v 2>/dev/null)"
OBJ="Go to https://example.com and assert the page title contains 'Example'"
case "$1" in
  npm)    t install npm install -g @testmuai/kane-cli; t version kane-cli --version
          du -sh "$(npm root -g)/@testmuai" 2>/dev/null | sed 's/^/SIZE /' ;;
  script) t install sh -c 'curl -fsSL https://raw.githubusercontent.com/LambdaTest/kane-cli/main/install.sh | sh'; t version kane-cli --version ;;
  npx)    t version npx -y @testmuai/kane-cli --version ;;
  setup)  t install npx -y @testmuai/kane-setup --ref cleanroom --skip-login; t version kane-cli --version
          ls -la ~/.claude/skills ~/.codex/skills ~/.gemini/skills ~/.agents/skills 2>&1 | head -30 ;;
  setup-noref) t setup npx -y @testmuai/kane-setup ;;
  skill)  t skill npx -y @testmuai/kane-cli-skill
          find ~ -path '*skills/kane-cli*' -name SKILL.md 2>/dev/null | sed 's/^/SKILLFILE /'
          ls -la ~/.testmuai/kaneai/agent-config 2>&1 | head ;;
  pnpm)   npm i -g pnpm@latest >/dev/null 2>&1; export PNPM_HOME=/root/.pnpm; export PATH=$PNPM_HOME/bin:$PNPM_HOME:$PATH
          t install pnpm add -g @testmuai/kane-cli; t version kane-cli --version
          t whoami kane-cli whoami; t run-agent kane-cli run "$OBJ" --agent --headless --timeout 60 ;;
  yarn)   t install yarn global add @testmuai/kane-cli; export PATH="$(yarn global bin):$PATH"; t version kane-cli --version ;;
  bun)    t install bun add -g @testmuai/kane-cli; export PATH="$HOME/.bun/bin:$PATH"; t version kane-cli --version ;;
  unauth) npm install -g --loglevel=error @testmuai/kane-cli >/dev/null 2>&1
          t whoami kane-cli whoami
          t run-plain kane-cli run "$OBJ"
          t run-agent kane-cli run "$OBJ" --agent --headless --timeout 60
          t noargs kane-cli
          t balance kane-cli balance
          t help sh -c 'kane-cli --help | head -60' ;;
  edge)   npm install -g --loglevel=error @testmuai/kane-cli >/dev/null 2>&1
          # what a non-interactive caller (agent, CI, container) meets before it is signed in
          t bare-objective kane-cli "$OBJ"
          t login-noninteractive timeout 25 kane-cli login </dev/null
          t login-oauth timeout 25 kane-cli login --oauth </dev/null
          t login-badkey kane-cli login --username nobody --access-key not-a-real-key </dev/null
          t tui timeout 10 kane-cli --tui </dev/null
          t doctor timeout 30 kane-cli doctor </dev/null
          t install-skill kane-cli install skill </dev/null
          echo "HELP_LINES $(kane-cli --help | wc -l) RUN_AT_LINE $(kane-cli --help | grep -n '^  run' | head -1 | cut -d: -f1)"
          kane-cli --help | sed -n '60,140p'
          kane-cli run --help | head -70
          find ~/.testmuai -maxdepth 4 2>/dev/null | head -40 | sed 's/^/TREE /'
          command -v google-chrome chromium chromium-browser 2>&1 | sed 's/^/CHROME /' ;;
  tty)    npm install -g --loglevel=error @testmuai/kane-cli >/dev/null 2>&1
          # the same first commands, but with a real terminal attached (script(1) gives each one a pty).
          # timeout --foreground: a background job that reads the terminal gets stopped and would never time out.
          pty() { script -qec "$*" /dev/null 2>&1 | sed -e 's/\x1b\[[0-9;?]*[a-zA-Z]//g' -e 's/\r//g' | grep -v '^[[:space:]]*$' | head -40; }
          t tty-login-oauth pty "timeout --foreground -k 3 20 kane-cli login --oauth"
          t tty-login pty "timeout --foreground -k 3 15 kane-cli login"
          t tty-run pty "timeout --foreground -k 3 30 kane-cli run \"$OBJ\""
          t tty-bare pty "timeout --foreground -k 3 10 kane-cli"
          t notty-login-oauth timeout 20 kane-cli login --oauth </dev/null ;;
  setup-login) # the one-command setup with its login step left in, with a terminal attached
          pty() { script -qec "$*" /dev/null 2>&1 | sed -e 's/\x1b\[[0-9;?]*[a-zA-Z]//g' -e 's/\r//g' | grep -v '^[[:space:]]*$' | tail -30; }
          t setup-with-login pty "timeout --foreground -k 5 200 npx -y @testmuai/kane-setup --ref cleanroom" ;;
  setup-answer) # the same, answering "n" to the status-bar question, to see what the login step shows
          t setup-answered python3 -c '
import os,pty,sys,time,select,re
pid,fd=pty.fork()
if pid==0: os.execvp("npx",["npx","-y","@testmuai/kane-setup","--ref","cleanroom"])
buf=b"";answered=None;t0=time.time();last=t0
while time.time()-t0<240:
    r,_,_=select.select([fd],[],[],1)
    if r:
        try: d=os.read(fd,4096)
        except OSError: break
        if not d: break
        buf+=d; last=time.time()
        if answered is None and b"[Y/n]" in buf: os.write(fd,b"n\n"); answered=time.time()-t0
    elif answered is not None and time.time()-last>25: break  # silent for 25 s after the answer: waiting on sign-in
txt=re.sub(r"\x1b\[[0-9;?]*[a-zA-Z]|\r|[\\|/-]{4,}","",buf.decode("utf8","replace"))
print("\n".join(l for l in txt.split("\n") if l.strip()).split("Turn it on?")[-1][-2500:])
print("QUESTION_ASKED_AT_SECONDS", None if answered is None else round(answered,1))
' ;;
esac
