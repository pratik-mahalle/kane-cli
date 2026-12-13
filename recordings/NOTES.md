# What the two recordings show

Times are seconds into each video, read frame by frame (one frame every 5 s, so ±5 s). Both were recorded on 13 December 2026 on my Mac (macOS, Apple Silicon, Node 22), Kane CLI 0.10.17. Before each, Kane CLI and `~/.testmuai` had been removed; my account already existed. So both are the "account exists, not signed in" journey. The very first install and sign-up happened earlier the same evening, unrecorded: [evidence/first-run](../evidence/first-run/README.md).

The stopwatch file `evidence/timings/agent-claude-*.tsv` was started after the agent had finished, so it only shows "already installed, already signed in". The video times below replace it.

## Recording 1: a person, product page → npm → sign in → first run ([kane-cli-setup-manual.mp4](kane-cli-setup-manual.mp4), 3 min 2 s)

| t | What happens |
|---|---|
| 0–30 | Product page, testmuai.com/kane-cli. Copy the npm command next to the hero. |
| 30 → 40 | `npm install -g @testmuai/kane-cli`: "added 92 packages in 11s". Nothing printed about what to do next. |
| 45–55 | `ls`, `cd demo`, `cd ..`: looking around for the next step. |
| 60 | `kane-cli login`. First line: `Skill update available: not installed → 0.1.4`. Then "Opening browser for login…" |
| 65–70 | Browser: accounts.**lambdatest**.com OAuth, "Authorization Successful". |
| 75 | Terminal: "Logged in via OAuth as prati [prod]. Press any key". Browser: "You're signed in. Head back to your terminal". |
| 80–85 | A picker: "Project & folder are required to save tests". One folder offered, preselected; Enter. "Login setup complete." |
| 95–100 | `kane-cli run "specly.xyz"`. A "Recording" box: `session ephemeral · use /name <name> to persist this session`. |
| 105 | A new Chrome window opens and the steps stream in the terminal. |
| **120** | **PASSED. 2 steps, 13.4 s, 6.95 credits.** |
| 125–140 | It offers to save: `name 2026-12-13T19-17-44 · enter save · esc discard`. Default name is a timestamp. |
| 145–155 | Saving: convert, compress, upload, finalise test case, download test code (about 10 s). Prints the test file path, a Test Manager share link and test-case link (lambdatest.com), then two prompts at once: "Rate this session" and "View evidence in browser? (y/N)". |
| 160 | My `N` went to the shell: `zsh: command not found: N`. The two stacked prompts lost the keystroke. |
| 165 | `kane-cli balance`: 1,163.30 credits. |

**Times:** product page → first verdict **2 min 0 s**. Install finished → signed in **35 s**. Install finished → first verdict **80 s**. Sign-in itself (command → back in terminal) **15 s**.

## Recording 2: Claude Code sets it up from the product page's setup prompt ([kane-cli-setup-with-claude-code.mp4](kane-cli-setup-with-claude-code.mp4), 3 min 17 s)

Claude Code, Opus 5.5, auto mode on.

| t | What happens |
|---|---|
| 10 | Product page: "Copy the setup prompt". Page says "Copied, now paste it into your coding agent". |
| 15 | Prompt pasted into Claude Code. |
| 25 | Agent reads npm metadata for both packages before installing. |
| 30 → 45 | `npm install -g @testmuai/kane-cli` (7 s), `kane-cli --version`. |
| 50–60 | Agent downloads the skill installer and reads its source before running it, then `npx @testmuai/kane-cli-skill@0.1.8`. |
| 65–95 | Fetches the hosted AGENTS.md. |
| 100 | Skill loaded in the session. Runs the skill's preflight script. |
| 110–125 | "Kane CLI isn't signed in, so I'm stopping at step 4 as you asked." Saves the prompt's step-6 rule ("before I call a UI change done, run a Kane CLI check") to memory. Status table: installed ✓, skill v0.1.8 ✓, Chrome ✓, signed in ✗. Tells me to run `kane-cli login`, "or type it here with the `!` prefix". Agent time so far: 1 min 48 s. |
| 130 | **Step-in 1.** `! kane-cli login` → `Provide --oauth, or --username and --access-key`. The `!` prefix has no interactive terminal, so plain login refuses. The agent explains and suggests `--oauth`. |
| 130–145 | **Step-in 2.** `! kane-cli login --oauth` → browser OAuth (lambdatest.com) → "Logged in as default [prod] via OAuth. Auto-selected project: KaneAI Generated. Auto-selected folder: Untitled. Setup complete." |
| **150** | **PASS: "Search For Products" box visible on the e-commerce playground. 3 steps, 16 s, about 14 credits, about 1,149 left.** Evidence pack path and Test Manager link reported. |

**Times:** setup prompt pasted → first verdict **2 min 15 s**. Times I stepped in: **2** (one failed sign-in, one browser sign-in), plus the click in the browser. Agent work with no human: 1 min 48 s.

## What the recordings add to the findings

1. **On a Mac, sign-in is fast and works.** Plain `kane-cli login` with a terminal goes straight to the browser and is done in about 15 s. The "Basic Auth preselected" screen and the `--oauth` crash I measured are on machines without a browser.
2. **The agent's suggested way to sign in fails first.** Claude Code offers the `!` prefix; there is no terminal there, so `kane-cli login` refuses instead of falling back to the browser. One wasted step-in on the most common agent path. Fix: with no terminal but a browser available, default to `--oauth`.
3. **One account, two homes for tests.** A person's login asks for a project and folder ("required to save tests"); an agent's `--oauth` login silently picks "KaneAI Generated / Untitled". The same user's tests land in different places depending on who signed in.
4. **A passing run does offer to save**, with a timestamp as the name. That answers an open question in Q1. Nobody is told that saved tests can be replayed.
5. **Two prompts stacked after the save** ("Rate this session" and "View evidence in browser? y/N") swallow input. My `N` went to the shell.
6. **After `npm install`, nothing says what to do next.** I spent 15–20 s looking around the folder before typing `kane-cli login`.
7. **Trial credits.** Balance plus the logged cost of each run puts my trial at about 1,200 credits before the first run (1,163.30 after three runs costing 32.4), not the 10,000 that the product's llms.txt states. Per run: 5.3–17.8 credits.
8. **The agent read before it ran.** It inspected npm metadata and the installer source before `npx`. Good behaviour, but it is also the agent spending 30 s on trust that a signed, documented installer could save.
