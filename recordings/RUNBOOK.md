# Recording runbook

*Recordings 1 and 2 were made (see [NOTES.md](NOTES.md)). Recordings 3 and 4 were not; the done-gate loop was run by hand instead ([evidence/dry-run-gate](../evidence/dry-run-gate/README.md)). This file is kept as the plan.*

How the four recordings are made, about 35 minutes in total. The steps are written so that anyone can repeat them. The Mac was checked on 13 December 2026: no `kane-cli` on the PATH, no global npm package, no Homebrew formula, no `~/.testmuai`, no Kane skill folder. So recording 1 is a true first run.

**Setup**

- Full-screen recording with the microphone on. Before each step, say what is expected; after it, say what was confusing.
- Two terminal panes side by side. Left: the stopwatch. Right: the work.
- Every command runs from the folder that holds this submission.
- The free trial is advertised as 10,000 credits for 7 days from sign-up (my account showed about 1,200), so the recordings are made close to submission.
- A recording ends with `q` then Enter in the stopwatch. It saves a `.tsv` in `evidence/timings/`. Those files are not edited.
- If anything errors, it is not fixed off camera. Type `i <what had to be done>` in the stopwatch and carry on.

---

## Recording 1. A person, from the product page (about 10 min)

Journey: product page → npm → person → no account → macOS → playground.

Left pane:

```bash
tools/stopwatch.sh human-npm
```

1. Open https://www.testmuai.com/kane-cli/ and find the install command as a new visitor would.
2. Paste `npm install -g @testmuai/kane-cli` in the right pane and, at the same moment, press Enter in the stopwatch.
3. When it finishes, do whatever seems to come next, without this file. Note where the next command was found. (The stopwatch stamps `installed` on its own.)
4. Sign in with `kane-cli login`. Create the account in the browser when asked. (Stamps `authenticated`.)
5. First run:

```bash
kane-cli run "Go to https://ecommerce-playground.lambdatest.io and verify the search box is visible"
```

6. When the verdict is on screen, run `echo $?` and then `kane-cli balance`. (Stamps `run_started` and `run_ended`.)
7. The learning steps. Before each, type a note in the stopwatch (`save`, `replay`), so the time to second feature is recorded:

```bash
kane-cli run "Go to https://ecommerce-playground.lambdatest.io, search for iPhone, and verify at least one result is shown" --name playground-search
```

```bash
kane-cli testmd run .testmuai/tests/playground-search_test.md
```

```bash
kane-cli balance
```

8. Stop the stopwatch (`q`).

Things to watch for, because Question 1 leaves them open: what the terminal prints right after sign-in, whether anything suggests a first run, whether a passing run offers to save itself, and what a replay costs.

## Reset between recordings (about 1 min, off camera)

Recording 2 needs the machine clean again. The account stays, so recording 2 is the "account exists, not signed in" case. These commands delete only what recording 1 created:

```bash
npm uninstall -g @testmuai/kane-cli
```

```bash
rm -rf ~/.testmuai ~/.claude/skills/kane-cli ~/.agents/skills/kane-cli ~/.gemini/skills/kane-cli
```

## Recording 2. A coding agent sets it up (about 10 min)

Journey: product page → "copy the setup prompt" → Claude Code → account exists, not signed in → macOS → playground.

Left pane:

```bash
tools/stopwatch.sh agent-claude
```

1. On the product page click **Copy the setup prompt**.
2. In the right pane open Claude Code in `demo/done-gate`:

```bash
cd demo/done-gate && git init -q && git add -A && git commit -qm "start" && claude
```

3. Paste the prompt and press Enter in the stopwatch at the same moment.
4. Every time a human has to act (approve a command, run the login, answer a question), type `i <what>` in the stopwatch. The count is the "times stepped in" number.
5. Stop when the agent reports pass or fail. Stop the stopwatch.

## Recording 3. The moment it gets used in Claude Code (about 8 min)

Same Claude Code session, new stopwatch label:

```bash
tools/stopwatch.sh gate-claude
```

1. In a third pane, serve the page:

```bash
python3 -m http.server 5173 -d demo/done-gate/app
```

2. Ask Claude Code: `Rename the signup button to "Create account" and make sure signup still works.`
3. Type a note in the stopwatch at each of three moments: the agent trying to finish, the hook blocking it, the Kane CLI verdict. Do not help the agent.
4. When it finishes, copy its last message into `evidence/timings/gate-claude-final-message.txt`, and the verdict file with `cp demo/done-gate/.kane/verdict.json evidence/timings/gate-claude-verdict.json`.

## Recording 4. The same moment in Cursor (about 7 min)

Cursor has no skill, so this is the `AGENTS.md` path.

```bash
tools/stopwatch.sh agent-cursor
```

1. Put the planted bug back (this shelves what Claude Code changed in recording 3), then add the instruction file the way the docs say:

```bash
cd demo/done-gate && git stash -u && curl -fsSL https://www.testmuai.com/kane-cli-agent/AGENTS.md >> AGENTS.md
```

2. Open the folder in Cursor, serve the page as in recording 3, and give the agent the same sentence.
3. Note whether it reaches for Kane CLI by itself, and how many times a human steps in.

---

## After the recordings

- Video files go in this folder, named `1-human-npm`, `2-agent-claude`, `3-gate-claude`, `4-agent-cursor`.
- The `.tsv` timings fill the table in Question 1 section 1 and every `[[ ]]` value in the samples.
- Any sentence in the samples that describes the planted-bug session is checked against recording 3 and rewritten if it went differently.
