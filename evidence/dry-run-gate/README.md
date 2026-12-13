# Dry run of the done-gate with the real Kane CLI (13 December 2026, 19:38–19:41 UTC)

A copy of `demo/done-gate` with the real, signed-in `kane-cli` 0.10.17, run by hand (not by an agent, not recorded). I played the agent's part myself: rename the button, try to finish, run the check, fix the bug, run it again.

| Step | What I did | What came back |
|---|---|---|
| 1 | Renamed the button to "Create account" only (bug left in) and ran the Stop hook | `{"decision":"block","reason":"You changed UI files (app/index.html) and there is no passing Kane CLI verdict for this exact change. Run: scripts/kane-verify.sh …"}` |
| 2 | `scripts/kane-verify.sh "Go to http://localhost:5174, type a@b.test in the Email field, click the 'Create account' button, and verify the page shows 'Welcome, a@b.test'"` | **failed**, exit 1. "Creating an account with a@b.test leaves the beta form on screen instead of showing the requested welcome message." Run 84.9 s, 1 min 44 s wall clock, 16.69 credits |
| 3 | Ran the hook again | block |
| 4 | Fixed the id in `app.js`, ran the same check | **passed**, exit 0. "created an account on localhost:5174". Run 29.4 s, 52 s wall clock, 5.34 credits |
| 5 | Ran the hook again | allowed (no output, exit 0) |

Full `run_end` lines, with local paths and share links removed: [run1-run_end.json](run1-run_end.json) (fail), [run2-run_end.json](run2-run_end.json) (pass).

## What the failure looked like

The fail is more than a red light. The `run_end` line carries a verdict an agent can act on:

- `reason_code: "assertion_error.confirmed_product_bug"`, `family: "application_issue"`, `severity: "major"`, `confidence: 0.94`
- `bug_title: "Create account does not show welcome message"`
- `suggestion: "Check the Create account button's submit handling…"`
- `agent_fault_assessment`: says the agent's steps were right, so the app is at fault, not the test

It also prints `evidence: view locally with kane-cli evidence serve <path>` on stderr: a local viewer of the run's screenshots.

## What it changed in my files

- `kane-verify.sh` read a `credits` field; the real field is `credits_consumed`, so credits came out `null`. Fixed in the demo, and the test's stand-in checker now uses the real field name.
- The test for "checker not installed" assumed `kane-cli` was absent from the machine. Now that it is installed, the test hides it from `PATH` itself.

## Notes for the recording

- The check runs headless: nothing appears in Chrome while it runs. The pass/fail shows up as one JSON line in Claude Code's tool output, then in the agent's reply.
- A failing run takes about 1.5–2 minutes, a passing one about 1 minute. There is dead air to fill.
- Balance before this dry run: 1,127 credits. A loop of fail + fix + pass cost 22 credits.
