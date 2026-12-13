# Question 1: Activation improvement plan for Kane CLI

The short version is that installing Kane CLI works on every route I tried, about 70 seconds in a clean container and 11 seconds on my Mac. With an account already made, I got from the product page to a first verdict in 2 minutes, and Claude Code got from the product page's setup prompt to one in 2 min 15 s, with me stepping in twice (both **recorded**). The trouble is sign-in and what comes after it. Sign-in is the only step that leaves the terminal, and while it takes 15 s on a Mac, inside a coding agent the suggested `! kane-cli login` refuses to run, and on a machine with no browser `--oauth` crashes. After install or sign-in nothing points to a first run: npm prints nothing and the one-command setup ends on `Kane CLI is installed and you are logged in.` What bothered me most is that my first objective, which had no URL, passed on a site I had not named and was saved as a reusable test. Fix those and every journey below gets shorter. The third problem is measurement: the source code on the setup command reaches about 1% of installs and its events stop at login, so the setup data alone cannot say which post produced a first verdict.

Everything up to sign-in is measured in clean containers. After sign-in I have two real runs on my Mac (13 December, timed from the CLI's own files, not recorded: [evidence/first-run](evidence/first-run/README.md)), and anything else after sign-in is read from the docs, the repo and the package source, and marked that way. My recorded journeys supply the rest.

How to read the labels:

- **Measured** means I ran it on 13 December 2026 and the raw log is in [evidence/clean-room/](evidence/clean-room/). Each install route ran in a brand-new Linux container on my Mac (Apple M4, Node 22.24, home broadband), so nothing was cached and my Mac stayed clean for the recorded runs.
- **Read** means I found it in the repo, the docs or the website and did not run it.
- **Recorded** means it comes from my two screen-recorded journeys ([recordings/NOTES.md](recordings/NOTES.md)). Anything still waiting on a run says "pending".

---

## 1. What I measured

### Time to install (paste the command → `kane-cli --version` passes)

| Route | Command | Time to install | Notes |
|---|---|---|---|
| npm | `npm install -g @testmuai/kane-cli` | **72.2 s** | 92 packages, **423 MB** on disk. npm prints "added 92 packages" and nothing about what to do next. |
| Install script | `curl -fsSL …/install.sh \| sh` | 71.6 s | A wrapper around the npm command, so it needs Node already. |
| npx, no install | `npx -y @testmuai/kane-cli --version` | 68.2 s | Every cold use pays the download. |
| One-command setup | `npx -y @testmuai/kane-setup --ref <code> --skip-login` | 71.2 s | Installs the CLI and the skill for three agents. With `--skip-login` it ends: `Done. Run "kane-cli login" when you are ready.` |
| One-command setup, login left in, terminal attached | `npx -y @testmuai/kane-setup --ref <code>` | question at 29 s | After the skill install it stops on a question: turn on a Claude Code status-bar add-on that edits `~/.claude/settings.json`? `[Y/n]`, default yes. Answered "n", it prints `Logging in to Kane` and runs plain `kane-cli login`, the screen in the next table. **Read** from its source: on success it prints `Kane CLI is installed and you are logged in.` and exits. The only "what next" is the skill installer's `Try it: open your agent in a project and say "check that the home page loads on my app"`, printed before the question and the sign-in screen. |
| Setup without `--ref` | `npx -y @testmuai/kane-setup` | 1.1 s, **exit 2** | Usage screen. Nothing is installed. |
| Skill only | `npx -y @testmuai/kane-cli-skill` | 1.0 s | Writes `~/.claude`, `~/.agents`, `~/.gemini` skill folders. Does not check that the CLI exists. |
| yarn | `yarn global add @testmuai/kane-cli` | **297.6 s** | Works. Four times slower. |
| pnpm | `pnpm add -g @testmuai/kane-cli` | 62.0 s | Works up to sign-in, and installed **0.10.16** while npm gave 0.10.17. The docs say pnpm is unsupported. |
| Alpine Linux | npm, `node:22-alpine` | 67.0 s | Works, after a warning on every command: `bundled Node runtime failed to start … falling back to system node`. |
| Node 18 | npm, `node:18` | 66.1 s | Installs and reports its version, after three "unsupported engine" warnings (dependencies ask for Node 20.19+ and 22.13+). The docs say Node 18+. |
| Node 18, setup | `npx -y @testmuai/kane-setup …` | 70.4 s | Works with an "unsupported engine" warning (the package asks for Node 20). |

### What a new user meets before sign-in

All **measured** on version 0.10.17 in a Linux ARM container. The first block has a terminal attached, as a person would, and the second has none, as an agent, a script or CI would. I repeated the first block on Linux x64 (emulated) and got the same crash and screens. On my Mac with a browser, plain `kane-cli login` went straight to the browser and was done in about 15 s (recording 1).

| With a terminal | What happens | Problem |
|---|---|---|
| `kane-cli` | Opens a "Login" screen with two choices. **"Basic Auth" is selected by default**; "OAuth (browser)" is second. | Good that the bare command leads to sign-in. But the default asks for a username and access key, which a new user does not have. |
| `kane-cli login` | The same screen | Same |
| `kane-cli login --oauth` | `kane-cli crashed: Uncaught exception: Error: spawn xdg-open ENOENT` | No browser on the machine, so it crashes. No URL is printed to open elsewhere. |
| `kane-cli run "…"` | A "Recording" box, then nothing for 30 seconds, when my harness stopped it | No "not signed in" message appeared in that time. |

| Without a terminal | What happens | Problem |
|---|---|---|
| `kane-cli run "…"` | `Not authenticated. Run: kane-cli login --oauth, or kane-cli login --username <user> --access-key <key>`, **exit 1** | The message is clear. The exit code is the one the docs define as "test failed". Setup errors are meant to be `2`. |
| `kane-cli run "…" --agent --headless` | Two JSON lines, then the same sentence as plain text. No `run_end` line. **Exit 1.** | An agent that follows the documented contract reads this as "the app is broken". |
| `kane-cli login --oauth` | The same crash, exit 1 | On a container, SSH box or cloud dev environment, browser sign-in is a dead end. |
| `kane-cli login` | `Provide --oauth, or --username and --access-key`, exit 1 | Fine, but `--oauth` then crashes as above. |
| `kane-cli` | `Usage: kane-cli "objective" for non-interactive mode.` | That form does not work: `kane-cli "objective"` answers `unknown command` and exits 2. |
| `kane-cli --help` | 94 lines. `run` first appears on line 72. | The one command a newcomer needs is below the fold, and the `config` entry near the top lists 26 sub-actions before it. |
| `kane-cli doctor` | `mobile runs are supported on macOS (Apple Silicon) only`, exit 2 | `doctor` checks mobile only. There is no command that answers "is my setup ready?". |
| `kane-cli install skill` | Installs skill **0.1.4** | `npx @testmuai/kane-cli-skill` installs **0.1.8**. Two installers, two versions. |

### My own timed journeys (recorded)

| | Recording 1: person, product page → npm → own site | Recording 2: Claude Code, product page setup prompt | My very first run (unrecorded) |
|---|---|---|---|
| Time to install | 11 s (npm's own figure) | 7 s | not captured |
| Time to authenticated | 35 s after install finished; sign-in itself 15 s | 2 min 10 s after the prompt was pasted | 2 min 1 s after install finished |
| First verdict (activation) | **passed**, 2 min 0 s from landing on the product page, 80 s after install | **passed**, 2 min 15 s after the prompt was pasted | **passed**, 4 min 16 s after install finished |
| Cost of that run | 6.95 credits | about 14 credits | 14.88 credits |
| Times I had to step in | not applicable | **2**: a sign-in that failed, then the browser sign-in | not applicable |

Both recordings are the "account exists, not signed in" journey, and I removed Kane CLI and `~/.testmuai` before each. The step-by-step timelines, read frame by frame, are in [recordings/NOTES.md](recordings/NOTES.md). The third column is my real first run on the Mac on 13 December, timed from the files the CLI wrote, not from the stopwatch.

The recordings showed that on a Mac sign-in works in about 15 s, so the sign-in problems below are about machines without a browser and about agents. The agent's own suggested sign-in (`! kane-cli login` inside Claude Code) failed first, because there is no terminal there and the CLI does not fall back to the browser. A person's sign-in also asks for a project and folder; an agent's silently picks "KaneAI Generated / Untitled", so one user's tests end up in two places. Details, and ten things it showed, are in [evidence/first-run/README.md](evidence/first-run/README.md). The most important one is that my first objective had no URL, was classified "ambiguous, confidence 0.15", and still **passed** on a site I had not named, then was saved as a reusable test with no URL in it. Install in a Linux container took 72 s, and the procedure for the rest is in [recordings/RUNBOOK.md](recordings/RUNBOOK.md).

The recorded times are read from the videos frame by frame (±5 s). I built [tools/stopwatch.sh](tools/stopwatch.sh) to stamp each stage automatically, but in recording 2 I started it after the agent had finished, so its file only shows "already set up" and the video times replace it.

---

## 2. Journey map

The brief's six dimensions multiply to several thousand combinations, and most never happen. These are the 16 I think do, each written as *start → install → who drives → account → where → first test*.

*Common* (1–5) is my judgement, not a count, informed by last week's npm downloads per platform package (Linux x64 3,287, Mac ARM 983, Windows 730, Mac Intel 654, Linux ARM 605), 152 downloads for the skill against 3,949 for the CLI, and 35 for the setup command. These cannot be turned into people: a CI pipeline reinstalls on every run and a laptop installs once, so Linux x64 is over-counted and laptops are under-counted by an amount I cannot see. You have the real split, and I would swap it in on day one. *Broken* (1–5) comes from what I measured or read, and *Score* is the product.

| Rank | Journey | Common | Broken | Score | Walked |
|---|---|---|---|---|---|
| 1 | **J1** Product page → npm → person → no account → Mac → playground | 5 | 3 | 15 | Install measured; recorded on my Mac with an existing account: first verdict 2 min 0 s from the product page. Sign-up step not recorded. |
| 1 | **J2** Any start → npm → person or agent → no account → **Linux with no display** (container, SSH, cloud dev environment) | 3 | 5 | 15 | Measured to the sign-in crash |
| 3 | **J3** Product page → "copy the setup prompt" → **Claude Code or Codex** → account exists, not signed in → Mac | 3 | 4 | 12 | **Recorded:** first verdict 2 min 15 s after pasting the prompt, 2 step-ins; the `!`-prefix sign-in it suggests fails first. |
| 3 | **J4** Any start → npm → **agent without the skill** (Cursor, Copilot) → `AGENTS.md` | 3 | 4 | 12 | File read and sized. Not walked: I dropped the Cursor recording. |
| 5 | **J5** GitHub README → npm → person | 3 | 3 | 9 | Read |
| 5 | **J6** Docs quickstart → npm → person → TUI | 3 | 3 | 9 | Read |
| 5 | **J7** Teammate's repo or own CI → **GitHub Actions** | 3 | 3 | 9 | Read |
| 8 | **J16** npm package page → `npx @testmuai/kane-cli` → person | 2 | 4 | 8 | Page read. Command measured. |
| 9 | **J8** Any start → **Windows** laptop | 2 | 3 | 6 | Not walked (no Windows machine). Score is a guess. |
| 9 | **J9** Skills directory → `npx @testmuai/kane-cli-skill` → agent with skill, CLI missing | 2 | 3 | 6 | Skill install measured |
| 9 | **J10** Teammate's repo → clone → own agent | 2 | 3 | 6 | Read |
| 9 | **J11** KaneAI dashboard → existing account → install | 2 | 3 | 6 | Not walked (needs an older account) |
| 13 | **J12** Coding agent suggests it unprompted | 1 | 5 | 5 | Not walkable today |
| 13 | **J13** First test is a **mobile app** | 1 | 5 | 5 | Read |
| 15 | **J14** Social post, blog or hackathon page → the command in the post → person | 1 | 3 | 3 | Setup command measured to the login step |
| 16 | **J15** Homebrew or install script → person on Mac | 1 | 2 | 2 | Script measured. Homebrew read. |

### Each journey: steps, where it breaks, what to change

**J1. Product page → npm → person → no account → Mac → playground.**
*Steps:* land on the page → copy `npm install -g @testmuai/kane-cli` → wait 72 s → see "added 92 packages" → go back to the page or docs to find the next command → `kane-cli login` → browser opens → create an account on `accounts.lambdatest.com` with Google, GitHub or a "Work email" → return to the terminal → `kane-cli --tui` or `kane-cli run "…"` → Chrome opens → verdict.
*Breaks:* after install the terminal says nothing, so the person leaves it to learn step two. Account creation sits in the middle of sign-in, on a different brand's domain, with a field labelled "Work email". The trial is 10,000 credits for 7 days, so a clock runs before the first run, and the quickstart's example objective is an Amazon search and add-to-cart, a slow first run on a site with bot checks.
*Change:* print the next command when install finishes, and have `kane-cli login` end by running a sample check. Lead the site with the one-command setup, and make the docs' first objective one line against the playground.

**J2. Linux with no display.**
*Steps:* install (72 s) → `kane-cli login --oauth` → **crash** (`spawn xdg-open ENOENT`).
*Breaks:* without a browser on the same machine the only working sign-in is a username and access key, and the docs describe where to find the key in three different ways ("Settings > Keys", "Profile → Account Settings → Password & Security", "profile/account settings"). A run before sign-in also exits `1`.
*Change:* a device-code sign-in (print a short URL and a code, wait), and exit `2` with a `run_end` line for "not signed in". The docs need one sentence and one screenshot for the access key.

**J3. Product page setup prompt → Claude Code or Codex → account exists, not signed in.** (With no account, the same journey adds sign-up inside the step-in below.)
*Steps (**read** from the prompt the button copies):* agent checks `kane-cli --version` → `npm install -g` → `npx @testmuai/kane-cli-skill` → reads a 21 KB `AGENTS.md` from the website → `kane-cli whoami` → **stops and asks the person to run `kane-cli login` in their own terminal** → runs a headless check on the playground → reports pass or fail.
*Breaks:* a forced step-in at sign-in, and the prompt and the skill disagree about it (the skill says the agent opens the sign-in page itself). The site's `llms.txt` says to start a new agent session after installing the skill and the prompt does not, so here the agent works from the web page and the designed first run (ready card, tour, result card) may never show, which my recording checks. Step 6, "from now on, before you tell me a UI change is done, check it", lives only in that conversation and is gone next session. And the prompt installs with plain npm, so the install has no source code.
*Change:* the agent instructions should use the setup command with a code, write the rule into `CLAUDE.md` or `AGENTS.md` instead of "from now on", and end with "start a new session". The product should ship a Stop hook so the rule is enforced ([demo/done-gate](demo/done-gate/)).

**J4. Agent without the skill (Cursor, Copilot).**
*Steps:* install → sign in → `curl … AGENTS.md >> AGENTS.md` → ask for a browser check.
*Breaks:* 21,390 bytes join every session's context whether or not the task touches a browser (the skill costs 1,071 bytes until used). No ready check, no tour, no result card, and the file says it was last checked against 0.10.6 while the CLI is at 0.10.17.
*Change:* a short always-on stub (when to call, the one command, how to read the result) plus a link, and for Cursor a rules file scoped to UI files.

**J5. GitHub README → npm → person.**
*Steps:* open the repo → scroll past the requirements-to-coverage material to "Install" → `npm install -g` → "First run": `kane-cli login`, then `kane-cli run "Go to https://example.com and assert the page title contains 'Example'"` → `echo $?`.
*Breaks:* the README is 676 lines. Install starts at line 131 and "First run" at line 175, after a hundred lines on generating tests from requirements, and it never mentions the one-command setup. It carries two different Discord invites.
*Change:* move install and first run to the top of the README, setup command first.

**J6. Docs quickstart → TUI.**
*Steps:* install → `kane-cli login` (or the access-key form) → `kane-cli whoami` → `kane-cli --tui` → type an objective → verdict; or `kane-cli run` from the command line.
*Breaks:* the quickstart says each run starts on the playground site, but the configuration page says the playground value counts as unset and a run with no URL fails. The installation page also shows expected output `0.1.0`.
*Change:* one statement of the default, and real version output.

**J7. GitHub Actions.**
*Steps:* add `LT_USERNAME` and `LT_ACCESS_KEY` secrets → add the Action → open a PR.
*Breaks:* the CI guide says "Do not call `kane-cli login` in CI", and the official Action calls it. The guide uses Node 20 and `setup-chrome@v1` where the Action uses Node 24 and `@v2`. Cold runners used to fail to start Chrome in time ([#94](https://github.com/LambdaTest/kane-cli/issues/94), closed), and the Action now sets a 60-second timeout and two retries, which the guide does not. Fork PRs get no comment.
*Change:* one docs recipe, copied from the Action, and a `kane-cli ci init` that writes the workflow and names the two secrets.

**J8. Windows.** I know the install script refuses Windows shells (**read**), PowerShell needs different syntax for the runtime tag (**read**), and three skill-install failures were reported and are now closed ([#117](https://github.com/LambdaTest/kane-cli/issues/117), [#152](https://github.com/LambdaTest/kane-cli/issues/152), [#153](https://github.com/LambdaTest/kane-cli/issues/153)). Windows was 12% of last week's platform downloads. I would walk it on a clean Windows VM with the same stopwatch before deciding anything. I have not, so its score is a guess.

**J9. Skills directory → skill first.** The person runs `npx @testmuai/kane-cli-skill` (1.0 s) and asks for a browser check; the ready card says the CLI is missing and offers the install, then a sign-in step-in and the run. The installer does not notice the CLI is absent, so it should offer to install the CLI and print the sign-in command.

**J10. Teammate's repo.** Someone clones, reads the `CLAUDE.md` block, installs the CLI and skill, signs in (not mentioned), asks the agent for a change, and it replays the saved tests. The `CLAUDE.md` block says "Setup for a new teammate: `npm install -g @testmuai/kane-cli`, then `npx @testmuai/kane-cli-skill`" and leaves out sign-in. Replaying also needs the recorded `output-<name>/` folders committed, and every member in the same Test Manager project (`org_mismatch` otherwise). The block should name the setup command with a repo code, and the product should give a clear message when a saved test has no recording.

**J11. KaneAI dashboard → existing account.** I expect the user to find the CLI from the dashboard, install, run `kane-cli login` with the existing account, pick a project and run. Not walked yet. I would first check whether the dashboard shows the CLI command at all, and whether a free-tier account's Test Manager link still says a plan is required ([#18](https://github.com/LambdaTest/kane-cli/issues/18), still open).

**J12. Agent suggests it unprompted.** Nothing makes an agent think of Kane CLI. Agents reach for Playwright, which has 12.5 million weekly downloads behind it in their training data. `llms.txt` exists and is good, so I think this is distribution, not onboarding: plugin marketplace, skills directories and awesome lists (see Question 2).

**J13. First test is a mobile app.** The path is install, sign in, `kane-cli doctor --target … --install`, build or upload the app, then `kane-cli run "…" --target emulator --app ./app.apk`. It needs an Apple Silicon Mac, Xcode or Android Studio and `kane-cli doctor --install`, or a paid device plan, so it should never be anyone's first run. The site and docs should route mobile visitors through a web first run.

**J14. Social post, blog or hackathon page → the command in the post.** A post shows one of two commands. Plain npm puts the reader on J1 without the product page, and the install cannot be traced. The setup command, `npx -y @testmuai/kane-setup --ref <code>`, is traceable but rare (35 downloads last week, and 273 and 332 on its two launch days). It installs the CLI (about 70 s) and the skill for three agents, then reaches the login step. With a terminal it pauses on a status-bar question before sign-in (**measured**), it finishes at login without a run (**read** from the package source), and with no `--ref` it exits 2 and installs nothing. Changes 1 and 3 below cover this.

**J15. Homebrew or install script.** One command, sign in, run, as J1. The script adds nothing to npm (same 72 s, same Node requirement), and the Homebrew formula depends on `node`, so it brings its own. I would keep Homebrew for people without Node, and drop the script or make it self-contained.

**J16. npm package page → `npx @testmuai/kane-cli`.**
*Steps (**read** from the page):* the page's Install section leads with `npx @testmuai/kane-cli` → its "Quick start" is `kane-cli --help` → nothing else.
*Breaks:* the page never mentions sign-in or `run`. `npx` pays the full download on a cold start (68 s **measured**) and leaves no `kane-cli` on the PATH, so the page's own quick start fails for someone who followed its first command, and the help it points to puts `run` on line 72. It says Homebrew needs "no Node", but the formula depends on `node` and installs it.
*Change:* the npm page should show the setup command, then one `run` line.

What people test first cuts across all of these.

| First test | Works as a first run? | Note |
|---|---|---|
| Sample playground | Yes | Proves the install, but nothing about the person's app. |
| Public site | Risky | Bot checks, consent banners. The README's `example.com` is safe and trivial. |
| **Localhost app** | **Best** | The skill's ready check already looks for a dev server on nine common ports. The terminal path does not. |
| Mobile app | No | See J13. |

---

## 3. Ranking, and the three to fix first

1. **J1, the person who installs with npm from the product page.** My best guess at the largest group, and its two breaks (silence after install, and sign-in) are shared by every other journey, so the fix pays out everywhere.
2. **J2, Linux with no display.** I cannot size this group, because Linux x64 is half of platform downloads and much of that is CI reinstalling. I rank it second on severity and direction, since sign-in here stops people with a crash, and the only way round is an access key the docs describe three ways. Cloud coding agents and cloud dev environments run on exactly this kind of machine.
3. **J3 and J4 together, the agent-driven setup.** This is the audience the product is built for, and the fix is the cheapest of the three: edit one prompt and one file, and ship a hook.

Windows (J8) is out because I have not walked it and the issues I found are closed; I would walk it before spending engineering time. CI (J7) matters for habit rather than activation, because nobody's first verdict happens there.

---

## 4. Funnel

The CLI already builds usage events. In a fresh container I found two local files under `~/.testmuai/kaneai/assurance/`. One holds events named `ASR_CMD_START` and `ASR_ERROR`, each with a `machine_id`, `user_type: anonymous`, a `host_agent` field, the command (`verb: login`) and the mode, and the other is a manifest listing every command I ran with its exit code. I ran with `DO_NOT_TRACK=1` and the events sat in a file called `telemetry-deadletter`, so I know their shape, not whether or where they are sent. If they are sent, most stages below can be built from them. I saw no **source** field anywhere, so nothing ties a machine to the `--ref` code it was installed with.

| Stage | Definition | Event to log | Where I expect the drop |
|---|---|---|---|
| **Signup** | Account created, nothing installed | `account_created` {method, source code} | Unknown to me. "Start free" on the product page goes to the register form, not to a command, so some people will sign up and never see the CLI. |
| **TTI**, time to install | Install command pasted → version check passes | `install` from `kane-setup` {code, install_id}; first `ASR_CMD_START` per `machine_id` {installer, source code} | Small. 72 s, and it worked on every route I tried. |
| **TTA**, time to authenticated | Install → confirmed login | `ASR_CMD_START` {verb: login, method, has_display} and its exit code | **My pick for the biggest drop.** See below. |
| **Skill install rate** | Share of installs that add the skill | `skill_install_result` (the installer prints it today; log it with the `machine_id`) | Public proxy: 152 skill downloads to 3,949 CLI downloads last week, about 4%. |
| **TTFR**, time to first run | Signup or install → first run started | `run` start {first: true, host_agent, target: playground, localhost or public} | **My pick for the second drop.** Setup's last step is the login check (**read**), and nothing I have seen starts a run. |
| **FTR**, first test run | First pass or fail on screen. **The activation event.** | `run_end` {status, exit_code, duration, credits} | |
| **FRSR**, first-run success rate | Share of first runs that end in a verdict, not an error | Same event, split by error class: auth, Chrome, no URL, timeout, credits | Lower for agents and for Linux, for the reasons in J2. Today "not signed in" would be miscounted as a failed test because of the exit code. |
| **D1, D7 return** | A run 1 day and 7 days after the first verdict | `run_end` per day per user | D7 lands on the day the trial credits expire, so read it with that in mind. |
| **Habit** | Saved test rate; CI run rate | `test_saved` (a run with `--name`), `testmd run` {replayed}, any run with `host_agent: github-action` | The stall between a first run and a first saved test. See section 5. |

**Why I expect sign-in to be the biggest drop.** I have no access to your funnel, so this is an argument, not a number. It is the only step that leaves the terminal, it creates an account in the middle of a task, and it changes brand and domain. For an agent it is a forced step-in. On a machine with no browser it crashes, and the sign-in screen preselects the method a new user cannot use (both **measured**). The issue tracker shows this step catching people before: [#21](https://github.com/LambdaTest/kane-cli/issues/21) and [#29](https://github.com/LambdaTest/kane-cli/issues/29) (browser sign-in fails silently), [#58](https://github.com/LambdaTest/kane-cli/issues/58) (login succeeds, backend rejects) and [#178](https://github.com/LambdaTest/kane-cli/issues/178) (Ubuntu and WSL). All four are closed; the crash I measured is on the current version. The first query I would run is login attempts against login successes, split by whether the machine has a display.

For agent journeys I report the same stages plus the number of times I had to step in.

---

## 5. Learning curve

### What a user learns, in order, and where it is taught today

| # | Capability | Command | Taught in the terminal | In the agent | In docs and site |
|---|---|---|---|---|---|
| 1 | A single run | `kane-cli run "…"` | Help examples (line 82 of 94) | Skill, first request | Everywhere |
| 2 | Saving a test | `… --name checkout` | Not offered (to confirm in my recording) | Offered once the person says they are building a suite | README line 200. **Missing from the flag table in the running-tests page.** |
| 3 | Running it again | `kane-cli testmd run <file>` | Help, last lines | Tour, result card | Good |
| 4 | Exploring an app | `kane-cli explore run` | No | Tour | A banner on the product page. Needs a Test Manager project. |
| 5 | Designing tests from requirements | `context ingest`, `design tests`, `cover` | No | Tour | The README **opens** with it, before install. |
| 6 | Running in CI | The Action, `testrun run --tags` | No | No | Two guides that disagree (J7) |
| 7 | Handing it to a coding agent | The skill, or the `CLAUDE.md` block | A one-line nudge (`run kane-cli install skill`) | Block written only when asked | Good |

Emails arrive after sign-up, so I have not seen them; I log what turns up in the first 7 days and add it here. On video there is a "Claude Code + Kane CLI" video ([YouTube](https://www.youtube.com/watch?v=cdiPVU2JBEs)) and a third-party tutorial with about 20,900 views ([YouTube](https://www.youtube.com/watch?v=oeChk5MpG84)). I have not watched either through, so I do not say what they teach.

### Gaps

The tour is written only for agents. The skill uses the first run's wait to explain saved tests, replays, requirements, Test Manager and evidence; I found no equivalent for a person at a terminal in the docs or the help. The CLI has a `hints_enabled` setting, but I have not seen what it prints after sign-in; my recording settles that.

I think the stall point is between 1 and 2. A passing one-off run feels complete, and nothing pulls the person towards saving it, though saving is where the value starts to compound (replays are fast and have no LLM cost on unchanged steps). It is a hypothesis; the check is the share of users with a first verdict who ever pass `--name`.

The README also inverts the order, teaching step 5 before step 1. Some things are unlikely to be found at all: `--name` (absent from its own flag table), `kane-cli evidence serve`, `testrun --tags --parallel`, and the fact that `doctor` is mobile-only. And step 6 needs a key nobody can find (three descriptions of where it lives).

### A learning path

My one rule is **one hint per verdict, about the next step only, never repeated once that step is done.** The CLI already has `hints_enabled: true` in its config, so the switch exists.

| Step | When it is taught | Format | What the product does by itself |
|---|---|---|---|
| First verdict on the playground | Inside setup | Terminal | Setup ends by running it (change 1) |
| The tour | During that first run's wait | Terminal, six lines | Same text the skill already uses |
| First verdict on their own app | Right after the first verdict | One line | Detects a dev server and prints the exact command with that port |
| Save it | After the first pass on their own app | One line | `Keep this as a test: add --name signup. Replays take seconds and cost far less than a first run.` |
| Run it again | After the first save | One line, then a comparison | Prints the replay command, then "first run 41 s, replay 6 s" from the user's own numbers |
| A suite | After the third saved test | One line | `kane-cli testrun run --parallel 3` |
| CI | After the suite passes twice locally | A generated file | `kane-cli ci init` writes the workflow and names the two secrets and where the key is |
| Hand to an agent | As soon as `~/.claude`, `~/.codex` or a `.cursor` folder is seen | One line at step 1, a file at step 3 | Offers the skill, then offers to write the repo block |
| Explore, requirements | After CI | A 3-minute video and a day-5 email | Nothing in the terminal until then |

`kane-cli next` would print where the user is on this ladder and the one command for the next rung.

Three emails, each sent only if that step is still undone, on day 0 (the one command), day 2 (no verdict yet: the sign-in fix for your environment) and day 5 (a verdict but no saved test: save and replay, and what happens to your tests when the trial ends).

### How the path differs for a coding agent

| | Person | Coding agent |
|---|---|---|
| Who is being taught | The person | Still the person. The agent already has the whole manual in the skill, so what is learned is trust and preference. |
| Where progress lives | Their memory | The repo and one config file. The agent remembers nothing between sessions, so saved tests, the `CLAUDE.md` block and the hook are the learning path. |
| Order | Run, save, replay, CI, agent | Agent first. Save is offered on the first pass, because a saved test is what the agent can replay next time without thinking. |
| Format | One line in the terminal | The "Next" row on the result card, two offers at most (already designed). |
| What to measure | Time to second feature | Whether the person accepts the offer, and whether the next session's first run is a replay or a fresh run |

The terms: time to second feature (first verdict → first save or replay); feature depth (how many of the seven the user has tried in 30 days); time to proficiency (first run → saved tests running in CI or from an agent); learning path completion (share whose saved tests run in CI, or are replayed by an agent, where installing the skill alone does not count); and stall point (the rung with the largest loss, which I expect to be "save it").

---

## 6. The five changes I would make first

| # | Change | Stage it fixes | Metric it moves | How to test it |
|---|---|---|---|---|
| 1 | **End setup with a verdict.** After a successful login, `kane-setup` and `kane-cli login` run one sample check (the playground, or a detected local dev server) and show pass or fail. | Time to first run, first test run | Activated users (a verdict on their own URL within 7 days) and D1 return. The sample verdict is not the measure: the change produces it by construction. | Split at `kane-cli login` success by `machine_id` hash, so every sign-in is in the test. `kane-setup` alone, at about 35 downloads a week, is too small to split. |
| 2 | **Sign-in that works where the user is.** Device-code flow when there is no display or an agent is driving. Exit `2` and a `run_end` with `error: not_authenticated` instead of exit `1`. | Time to authenticated, first-run success rate | Login success rate on machines without a display; step-ins per agent journey (target: one, the approval click) | Before and after by environment. Re-run [tools/clean-room](tools/clean-room/) on the release: the crash row should become a URL and a code. |
| 3 | **Carry the source code through to the first run.** `kane-setup` saves `{ref, install_id}` locally, the CLI sends it with its events, `--ref` defaults to `direct`, and the product page, the setup prompt, the README and `AGENTS.md` all show the setup command. | Measurement of every stage | Share of new machines with a source: about 1% today by the npm proxy, target 50% | Reconcile weekly, sourced installs against npm downloads. [tools/ref/ref.py](tools/ref/ref.py) reports the funnel per code. |
| 4 | **Teach the next step after every verdict** (learning). One line per verdict, the agent's tour in the terminal, and `kane-cli next`. | Habit: the stall between first run and first saved test | Time to second feature; saved test rate within 7 days | Hold out 20% of machines by `machine_id` hash with hints off. First, read what `hints_enabled` already prints; if it covers some rungs, this change fills the rest. |
| 5 | **Make the agent setup stick.** Rewrite the setup prompt (setup command with a code, write the rule into the repo, start a new session). Ship the Stop hook as `kane-cli install hook`. Replace the 21 KB always-on `AGENTS.md` with a short stub. | Skill install rate, agent share, D7 return | Share of second-session runs started by an agent | Two versions of the product-page prompt, told apart by code suffix. |

Smaller fixes I would hand over on day one are in the [appendix](#appendix-smaller-things-i-found).

---

## 7. Definitions, and the one number

I use these terms the same way in both documents.

- **Activation event:** the first verdict on screen, pass or fail and not an error. This is the brief's definition and the moment the funnel counts.
- **Activated user:** an account whose first verdict **on a URL they chose** comes within 7 days of install, the length of the trial. A verdict on the playground proves the install, and a verdict on their own app proves the product.
- **Proficient user:** at least 3 saved tests, replayed on 3 or more separate days inside 30 days, with at least one replay started by CI or by a coding agent.

**The one number is the first-hour verdict rate.** It is the share of people running any `kane-cli` command for the first time this week who reach the activation event within 60 minutes. "People" means interactive machines, so CI runs are left out (the `CI` variable, or `host_agent: github-action`) and a signed-in account counts once however many machines it uses. Otherwise every container and pipeline run would count as a new user who never activated. It folds install, sign-in, first run and first-run success into one figure, it moves the day after a fix ships (unlike D7), and it cannot be raised by sign-ups that never install. It is the leading number; activated users is the lagging one I would report beside it, so that a change which only produces playground verdicts does not look like a win.

---

## Appendix: smaller things I found

1. `kane-cli` with no terminal recommends `kane-cli "objective"`, which fails (**measured**).
2. `kane-cli install skill` gives skill 0.1.4; `npx @testmuai/kane-cli-skill` gives 0.1.8 (**measured**).
3. pnpm installed 0.10.16 while npm installed 0.10.17, and the docs still call pnpm unsupported (**measured**).
4. The install page shows expected output `0.1.0`.
5. The quickstart and the configuration page disagree on the default start site.
6. Minimum Node is 18 in six places, 20 in the changelog and in `kane-setup`, 24 in the Actions.
7. The CI guide forbids `kane-cli login`; the official Action uses it.
8. Two different Discord invites in the README.
9. `lambdatest.com` appears on 45 lines in 26 files, `testmuai.com` on 26 lines in 14. Sign-up, the playground, evidence links and Test Manager links all sit on the old domain.
10. The troubleshooting page ends with an unfilled template: "please file an issue at `<your TestmuAI support channel>`".
11. Thirteen places say a feature needs "the next release after 0.10.0-rc.3". The CLI is at 0.10.17.
12. Replays are "no LLM cost" in one page and "far fewer credits" in another. No page states what a run costs.
13. The changelog says telemetry is "always on, there is no opt-out" in one entry and "zero-cost when disabled" in another, and `kane-setup` documents `DO_NOT_TRACK=1`.
14. The hosted `AGENTS.md` says it was last checked against 0.10.6.
15. The help example `kane-cli run "Search for a laptop"` has no URL, which the agent rules say every run needs.
16. `--name` on `run` is missing from the run-options table.
17. The npm package page's quick start is `kane-cli --help`, and its first install command is `npx`, which leaves no `kane-cli` on the PATH.
18. The npm page says Homebrew needs "no Node"; the formula depends on `node`.
19. The sign-in screen preselects "Basic Auth" over "OAuth (browser)" (**measured**).
20. The one-command setup asks an unrelated yes/no question (a status-bar add-on, default yes, edits `~/.claude/settings.json`) between the install and the sign-in (**measured**). An agent running the command cannot answer it.
