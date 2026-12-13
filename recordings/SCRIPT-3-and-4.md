# Recordings 3 and 4: full spoken script

*Recordings 1 and 2 were made (see [NOTES.md](NOTES.md)). Recordings 3 and 4 were not; the done-gate loop was run by hand instead ([evidence/dry-run-gate](../evidence/dry-run-gate/README.md)). This file is kept as the plan.*

Word-for-word lines for the two "moment it gets used" recordings. **Bold** is what you do. Text in quotes is what you say. `[Brackets]` are filled in with what you actually see; never say a result before it happens.

The agent will not follow a script, so each recording has a main path and short prepared lines for the other things it might do. Pick the one that matches and keep going.

---

## Before recording 3 (off camera, 2 minutes)

From the `kane-cli-assignment` folder:

```bash
cd demo/done-gate && git init -q && git add -A && git commit -qm "start" && cd ../..
```

(Skip that line if recording 2 already did it. `git status` inside `demo/done-gate` should say "nothing to commit".)

```bash
python3 -m http.server 5173 -d demo/done-gate/app
```

Leave that server running in its own pane for both recordings. Then check:

- `kane-cli whoami` shows you signed in, and `kane-cli balance` shows credits.
- http://localhost:5173 opens in Chrome. Click **Sign up**: nothing happens. That is the planted bug; leave it.
- Screen layout: Chrome with the page on the left, terminal with Claude Code on the right, the stopwatch in a small pane.
- Start Screen Studio.

---

## Recording 3. The moment of "done", in Claude Code (about 8 minutes)

### Opening (30 seconds)

**Stopwatch pane:** `tools/stopwatch.sh gate-claude`

> "In the first two recordings I set Kane CLI up. This one is about the moment it should actually earn its place: when a coding agent says 'done'.
>
> Agents say 'done' when the code looks right. Nobody clicks the button. You can put 'please test your work' in CLAUDE.md, but that's a request, and the agent can skip it.
>
> So I built a small hook for Claude Code. About thirty lines of bash. Every time the agent tries to end its turn, the hook checks: did you change any UI files? If yes, is there a passing Kane CLI check for exactly these changes? If not, it sends the agent back."

### Show the bug (30 seconds)

**Switch to Chrome. Type an email, click Sign up.**

> "Here's the app. A signup page. I type an email, click Sign up, and… nothing. There's a planted bug. The click handler is attached to an element ID that doesn't exist. The code looks fine, there's no error, and a linter wouldn't catch it.
>
> I know about the bug. Claude Code doesn't. I'm going to give it a normal request, one that touches this button, and I'm not going to help it."

### The request (15 seconds)

**Switch to the terminal. Start Claude Code in the demo folder:**

```bash
cd demo/done-gate && claude
```

**Paste exactly:**

```
Rename the signup button to "Create account" and make sure signup still works.
```

**Press Enter, and press Enter in the stopwatch at the same moment.**

> "That's the whole request. Rename a button, and make sure signup still works. Clock starts."

### While it edits (about 1 minute)

> "It's reading the files. `[Say what it's doing: opening index.html, app.js…]`"

If it asks permission to edit a file, **approve it** and type `i approved edit` in the stopwatch.

> "It asked to edit a file, so I approved. That counts as stepping in once."

### Main path: it tries to finish and the hook blocks it

**When it writes its "done" message, type `finish` in the stopwatch.**

> "Here it is. The agent thinks it's done: `[read its claim, e.g. 'I renamed the button to Create account']`."

**When the hook message appears, type `blocked`.**

> "And this is the hook. It says: you changed UI files and there's no passing Kane CLI check for this change. Run the check, and don't call it done until it passes. The agent can't just end the turn now."

**When it runs `scripts/kane-verify.sh`, read the sentence it wrote.**

> "It's writing its own test in plain English: `[read the objective it passes]`. That goes to Kane CLI, which opens a real Chrome, headless, and does exactly that."

If it asks permission to run the script: **approve**, `i approved kane-verify`.

**When the verdict comes back, type `verdict`.**

If it **fails** (expected):

> "Failed. Kane clicked the button and nothing happened: `[read the summary line]`. That took `[n]` seconds and `[n]` credits. Now watch what the agent does with that."

> "It's reading the failure… `[say what it changes, e.g. it found the ID mismatch in app.js]`. It's running the check again."

When the second run **passes**:

> "Passed. `[read the summary]`. Now the hook lets it finish, and the reply includes the verdict and a link to the evidence."

### Other things it might do (pick one, then carry on to the closing)

**It finds the bug by reading the code, before it tries to finish:**

> "Interesting, it spotted the wrong ID just by reading the code. Good. It still has to prove it, though: let's see if the hook makes it run the check." `[Then: say whether it was blocked and what the verdict was.]`

**The first check passes even though the bug is still there:**

> "That's a pass, but I know the button is still broken. Let me look at what it asked Kane to check: `[read the objective]`. It wrote a weak check. That's the limit I wrote in the README: the hook proves a check passed, not that it was the right check." **Click the button in Chrome to show it's still broken.**

**Kane CLI can't run (setup error, no credits, no Chrome):**

> "Kane couldn't run at all: `[read the message]`. The hook lets the turn end, but marks it UNVERIFIED. It never traps the agent on something it can't fix." `[type i <what broke>]`

**It gets stuck or loops:**

> "It's going round in circles. Claude Code overrides a stop hook after eight blocks in a row, so this is a strong nudge, not a guarantee." **Stop it with Esc** and type `i stopped the agent`.

### Proof (30 seconds)

**Switch to Chrome, reload, type an email, click "Create account".**

> "Back in the browser. The button now says Create account. I type an email, click it… `[say what happens: 'Welcome, …' appears]`. That's the bug the agent was never told about, found and fixed because it wasn't allowed to say 'done' without a real browser check."

### Closing (30 seconds)

**Stopwatch: `q` then Enter.**

> "Stopping the clock. From request to a verified 'done': `[read the time]`. Kane CLI ran `[n]` times, cost `[n]` credits in total, and I stepped in `[n]` times, all of them permission prompts.
>
> This is where I think Kane CLI fits in an AI coding workflow. Not as one more tool the agent may or may not remember. As the thing that stands between the agent saying 'done' and the developer believing it."

### After stopping the recording (off camera)

- Copy Claude Code's last message into `evidence/timings/gate-claude-final-message.txt`.
- `cp demo/done-gate/.kane/verdict.json evidence/timings/gate-claude-verdict.json`
- Leave Claude Code open or close it; recording 4 does not need it.

---

## Before recording 4 (off camera, 2 minutes)

From the `kane-cli-assignment` folder. This puts the planted bug back (Claude Code's fix is shelved, not lost) and adds the instruction file the docs tell non-Claude agents to use:

```bash
cd demo/done-gate && git stash -u && curl -fsSL https://www.testmuai.com/kane-cli-agent/AGENTS.md >> AGENTS.md && cd ../..
```

Then check:

- The server from recording 3 is still running on port 5173.
- Reload http://localhost:5173: the button says **Sign up** again and clicking it does nothing.
- Open the folder in Cursor: `cursor demo/done-gate`. Open the agent chat (Agent mode, not Ask).
- Screen layout: Chrome on the left, Cursor on the right, stopwatch in a small pane.

One honest caveat for yourself: the Kane skill is now installed on this Mac (in `~/.claude/skills` and `~/.agents/skills`), and the hook folder `.claude/` is still in the repo. Cursor may or may not read either. Don't assume; just say what you see.

---

## Recording 4. The same moment, in Cursor (about 7 minutes)

### Opening (30 seconds)

**Stopwatch pane:** `tools/stopwatch.sh agent-cursor`

> "Same app, same planted bug, same request. This time in Cursor.
>
> The difference: my hook is built for Claude Code. For other agents, Kane's docs say to add an AGENTS.md file to the repo, which tells the agent when and how to use Kane CLI. I've added it exactly as the docs say. So this is the path most non-Claude users get: an instruction file, and nothing that enforces it.
>
> The question is simple. Does Cursor reach for Kane CLI by itself, at the moment it says 'done'?"

**Optional, 10 seconds: open AGENTS.md in Cursor and scroll it.**

> "This is the file. It's long: `[say the line count shown in Cursor]` lines."

### The request (15 seconds)

**In Cursor's agent chat, paste exactly:**

```
Rename the signup button to "Create account" and make sure signup still works.
```

**Press Enter, and Enter in the stopwatch at the same moment.**

> "Same sentence, word for word. Clock starts."

### While it works

> "It's `[say what it's doing]`."

Every time Cursor asks you to approve a command or a file change: **approve**, type `i <what>` in the stopwatch, and say:

> "It needs my approval to `[what]`. Stepping in."

### Path A: it uses Kane CLI on its own

**Type `verdict` in the stopwatch when the Kane result appears.**

> "It's reaching for Kane CLI by itself. It wrote this check: `[read the objective]`. And the verdict: `[pass/fail, read the summary]`."

If it failed and then fixed the bug:

> "It read the failure and fixed `[what]`. Second run: `[result]`. So the AGENTS.md file was enough here."

### Path B: it says "done" without checking

**Type `finish` in the stopwatch when it claims it's done.**

> "And it's done. It says `[read its claim]`. It didn't run Kane CLI, and it didn't open a browser. Let's see."

**Switch to Chrome, reload, type an email, click the button.**

> "The button says Create account. I click it… nothing. The bug is still there. The agent said 'make sure signup still works' was taken care of, and it wasn't.
>
> This is exactly the gap. The instruction to use Kane CLI is in the repo. The agent had it. It just didn't use it, because nothing makes it."

**Now nudge it once. Type `i asked it to check with Kane CLI` in the stopwatch, then in Cursor:**

```
Check it with Kane CLI before you call it done.
```

> "One nudge from me, which is what a real developer would have to remember to do every time."

> "`[Say what happens: what check it wrote, the verdict, whether it fixes the bug]`."

### Path C: something else

**It says it can't run Kane CLI (sandbox, permissions, not found):**

> "It tried, but `[read the error]`. `[Say what you did to unblock it]`." `[type i <what>]`

**It asks you whether to test:**

> "It's asking me whether it should test. That counts as stepping in, and it's a question the developer shouldn't need to answer." `[Answer yes; type i answered test question]`

### Proof (20 seconds)

**Chrome: reload, type an email, click the button.**

> "Final check in the browser: `[say what happens]`."

### Closing (40 seconds)

**Stopwatch: `q` then Enter.**

> "Stopping the clock. Cursor `[did / didn't]` use Kane CLI on its own. I stepped in `[n]` times. Time to a verified result: `[read it, or say 'it never got verified']`.
>
> Side by side with Claude Code: with the hook, checking wasn't optional, and the agent found a bug nobody told it about. With an instruction file alone, `[one sentence on what happened]`.
>
> That's the main point of my plan. Kane CLI's job in an AI coding workflow is the moment an agent says 'done'. Getting it installed is the easy part. What makes it stick is being wired into that moment, through a hook or a skill, not just mentioned in a file the agent may or may not read."

### After stopping the recording (off camera)

- Save Cursor's last message into `evidence/timings/agent-cursor-final-message.txt`.
- If it ran a check: `cp demo/done-gate/.kane/verdict.json evidence/timings/agent-cursor-verdict.json` (only if the file exists; Cursor might have run `kane-cli` directly instead of the script).
- Tell me in chat which path happened. The closing line in Q2's "Two tools" section gets written from that.
