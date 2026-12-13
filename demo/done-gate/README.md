# done-gate

A Claude Code Stop hook that will not let the agent finish a UI change until a real browser has clicked through it and passed.

A line in `CLAUDE.md` asking the agent to verify its work is a request. A Stop hook runs every time the agent tries to end its turn, and it can refuse.

## What is here

| File | What it does |
|---|---|
| `.claude/settings.json` | Registers the Stop hook |
| `.claude/hooks/done-gate.sh` | Blocks the turn from ending while UI files have changed and no passing verdict exists for exactly those changes |
| `scripts/kane-verify.sh` | Runs one Kane CLI check and saves the verdict against a fingerprint of the current changes |
| `app/` | A signup page with one planted bug: the click handler is bound to an id that does not exist |
| `test/gate.test.sh` | Checks the gate's cases with a stand-in checker. No account or browser needed |

## Try it

Needs `git`, `jq`, Claude Code, and a signed-in `kane-cli`:

```bash
npx -y @testmuai/kane-setup --ref gh.donegate.readme
```

Then, in this folder:

```bash
git init -q && git add -A && git commit -qm start
```

```bash
python3 -m http.server 5173 -d app
```

Open Claude Code here and ask: `Rename the signup button to "Create account" and make sure signup still works.`

What the gate is built to produce: the agent renames the button and tries to finish; the hook sends it back with the command to run; Kane CLI clicks the button in Chrome and reports that nothing happened; the agent fixes the id, the check passes, and the turn ends. The hook side of that is tested. The full session with a real checker is the recording.

## How the gate decides

1. No UI file changed (html, css, js, jsx, ts, tsx, vue, svelte): allow.
2. A verdict exists for this exact set of changes and it passed: allow.
3. The checker could not run at all (not signed in, no Chrome, no credits): allow, and print `UNVERIFIED`. The gate never blocks on something the agent cannot fix.
4. `kane-cli` is not installed (a teammate who just cloned the repo): block once, have the agent tell the person the one setup command, then allow. Set `DONE_GATE_REF` to a code for your repo and that install is traced to it.
5. Anything else: block, and tell the agent what to run.

Edit one more line after a pass and the fingerprint changes, so the gate asks again.

## Two things worth knowing

- Claude Code overrides a Stop hook after it has blocked eight times in a row ([hooks reference](https://code.claude.com/docs/en/hooks)). This gate is a strong nudge with a record, not a guarantee.
- `kane-cli` 0.10.17 exits `1` (the code for "test failed") when it is not signed in, and prints no `run_end` line. `kane-verify.sh` treats a missing `run_end` as a setup error so the agent does not go looking for an app bug.

## Use a different checker

The hook only reads `fingerprint` and `status` from `.kane/verdict.json`. Replace the `kane-cli run` line in `scripts/kane-verify.sh` with anything that can say `passed` or `failed`.

## Check the gate itself

```bash
bash test/gate.test.sh
```

## Not done

- **It proves a check passed, not that it was the right check.** The agent writes the sentence Kane CLI runs, and could write a weak one. It could also write the verdict file by hand. The gate raises the cost of a false "done"; a human still reads the verdict line. Pinning the checks to saved tests in the repo would close most of this.
- Tested with a stand-in checker only. The recorded session with a real, signed-in `kane-cli` is listed in the top-level README.
- Changes that are already committed are not gated. It looks at the working tree.
- No Windows version.
