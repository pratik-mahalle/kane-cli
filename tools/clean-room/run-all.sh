#!/usr/bin/env bash
# Runs each install route in a brand-new container (never had Kane CLI) and saves the raw log.
# Usage: run-all.sh            (all routes)   |   run-all.sh npm@node:22-bookworm
set -u
here=$(cd "$(dirname "$0")" && pwd); out="$here/../../evidence/clean-room"; mkdir -p "$out"
runs=(${@:-npm@node:22-bookworm script@node:22-bookworm npx@node:22-bookworm setup@node:22-bookworm
      setup-noref@node:22-bookworm skill@node:22-bookworm unauth@node:22-bookworm pnpm@node:22-bookworm
      yarn@node:22-bookworm npm@node:22-alpine npm@node:18-bookworm-slim setup@node:18-bookworm-slim})
for r in "${runs[@]}"; do
  mode=${r%@*}; img=${r#*@}; log="$out/${mode}__${img//[:\/]/_}${PLATFORM:+__${PLATFORM//\//-}}.log"
  echo "== $mode on $img"
  sh=bash; [[ $img == *alpine* ]] && sh=sh
  [[ $img == *alpine* ]] && pre='apk add -q bash bc curl >/dev/null 2>&1;' || pre=''
  # PLATFORM=linux/amd64 runs the route under emulation.
  # ponytail: 15 min cap per route; a hang is itself a finding and gets recorded as exit 124.
  timeout 900 docker run --rm ${PLATFORM:+--platform "$PLATFORM"} -v "$here/walk.sh:/walk.sh:ro" "$img" sh -c "$pre bash /walk.sh $mode" >"$log" 2>&1
  echo "CONTAINER_EXIT $?" >>"$log"
  grep -E '^(T |ENV|SIZE|CONTAINER_EXIT|SKILLFILE)' "$log"
done
