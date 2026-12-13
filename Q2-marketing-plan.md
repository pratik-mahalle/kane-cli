# Question 2: Action plan to market Kane CLI

**Measured** means I ran or counted it myself on 12–13 December 2026, with files in [evidence/](evidence/). Community quotes, install and member counts were gathered by a research agent on 12 December, listed with links in [evidence/audience/sources.md](evidence/audience/sources.md). I re-checked the GitHub and Hacker News items on 13 December. Reddit blocks automated readers, so I haven't re-read those threads in a browser.

---

## Part A. Who this is for

Agents say "done" before anyone looks at the screen.

| Segment | Testing today | First? |
|---|---|---|
| **1. Solo builders shipping with a coding agent** | Click through by hand; some add Playwright MCP | **Yes.** Decide alone, in minutes. |
| 2. Product engineers on agent-heavy teams | A thin Playwright or Cypress suite, PR review | Second. Needs repo agreement and CI secrets. |
| 3. Testers and SDETs | Maintain selectors | Later. KaneAI already serves them, and QA forums distrust the brand ("Fake reviews, a lot of marketing."). |
| 4. Engineering leads | Want proof before merge | Later. Their first question is "who else uses it". |

**First segment: solo builders using Claude Code on a web app with real flows** (sign-up, checkout, dashboards). The pain is posted weekly in Kane CLI's own terms, and one person with one command needs nobody's approval. Kane CLI's best path is built for Claude Code, where the skill costs 1,071 bytes of context until used; Cursor gets a 21,390-byte file in every session (**measured**). And what they adopt is files in a repo, so it reaches teammates without a sales call.

A day goes prompt, edit, unit tests or `curl`, "done", then the human opens the browser: "I still don't really trust "done" until I open the app myself and click through the flow." ([r/ClaudeCode, 66 comments](https://www.reddit.com/r/ClaudeCode/comments/1wdgt78/how_are_you_verifying_claude_codes_changes/)). The common workarounds are the Playwright plugin (319,887 installs on [Claude's marketplace](https://claude.com/marketplace/plugins)), Chrome DevTools MCP (102,569), a Stop hook, or a second reviewer agent ("Then you're QA for two agents.").

When it goes wrong, they say so.

- "Claude often says a task is done, then I test it and it's broken. I end up being the QA for my own agent." ([r/ClaudeAI, 8 Dec 2026, 52 comments](https://www.reddit.com/r/ClaudeAI/comments/1yg0eze/how_do_you_stop_claude_code_saying_done_when_it/))
- "Claude Code consistently claims UI features "work" based on API/curl tests and code reading, without ever opening the actual application to verify visually." ([anthropics/claude-code#38948](https://github.com/anthropics/claude-code/issues/38948), checked)
- "the agent writes code but never sees what it actually looks like in the browser." ([Show HN: ProofShot, 161 points](https://news.ycombinator.com/item?id=47499672), checked)

They find tools through question threads on r/ClaudeCode and r/ClaudeAI, YouTube builders, the Claude Code team on X, and lists (the plugin marketplace, [awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code), [skills.sh](https://skills.sh/)). They try something when it is one command, runs inside their agent, costs nothing to start, and the post shows a real screen.

They ignore vendor voice. A November post praising Kane CLI drew "It really feels like a bot, not an actual person with a problem." ([r/Playwright](https://www.reddit.com/r/Playwright/comments/1xw3uhd/playwright_cli_vs_playwright_mcp/)), while a staff post that opened with a disclosure was argued with on substance ([r/AI_Agents](https://www.reddit.com/r/AI_Agents/comments/1ujo0it/your_coding_agent_says_done_it_never_actually/)). Question posts get 20 to 66 comments and "I built X" posts sit near one upvote.

Kane CLI isn't where they look. It's missing from Anthropic's plugin marketplace and awesome-claude-code, with 9 installs on skills.sh.

---

## Part B. Where Kane CLI plugs in

```mermaid
flowchart LR
  A[1. Agent writes code] --> B[2. App runs locally]
  B --> C[3. Change reviewed]
  C --> D[4. PR opens]
  D --> E[5. CI runs]
  E --> F[6. Ships]
  A -. "K1 after-edit check" .-> B
  B -. "K2 'done' gate" .-> C
  C -. "K3 evidence link" .-> D
  D -. "K4 PR verdict" .-> E
  E -. "K5 saved tests replay" .-> F
  F -. "K6 post-deploy smoke" .-> A
```

| Point | What Kane CLI does | Trigger today | State |
|---|---|---|---|
| **K1** after an edit | `kane-cli run "Go to http://localhost:3000 and …" --agent` | The skill matching "test, verify, check" | Works. Depends on the model choosing to. |
| **K2** before "done" | Same run, as the condition for ending the turn | None | **Missing.** Built: [demo/done-gate](demo/done-gate/) |
| **K3** review | Evidence pack and `test_url` in the PR text | The agent, if told | Works, not automatic |
| **K4** PR opens | One verdict comment from the GitHub Action | `on: pull_request` or an `@kane-cli` comment | Works. No comment on fork PRs. |
| **K5** CI | `kane-cli testrun run --tags smoke`, replayed | Workflow file | Works. Needs two secrets. |
| **K6** after deploy | Saved tests against production | Cron | No recipe in the docs |

Ways in today are the skill (Claude Code, Codex CLI, Gemini CLI), an `AGENTS.md` append (Cursor, Copilot), a Kiro power, an Antigravity plugin, the GitHub Action, the terminal and TUI, and the one-command setup.

**Two tools.** In Claude Code, recorded ([recording 2](recordings/NOTES.md)), I pasted the product page's setup prompt and the agent installed the CLI and skill (reading the installer's source first), loaded it, ran its preflight, stopped at sign-in as the prompt says, and saved the prompt's rule "before I call a UI change done, run a Kane CLI check" to its memory. I stepped in twice to sign in, then it passed on the playground, 2 min 15 s from paste to verdict. That saved rule is fit point K2 as a promise, and the hook below makes it a condition.

For the moment of "done" I ran the done-gate hook in [demo/done-gate](demo/done-gate/README.md) with the real Kane CLI, playing the agent's part ([evidence](evidence/dry-run-gate/README.md)). The hook blocked the "done", Kane clicked the renamed button and failed in 85 s for 16.7 credits, with a verdict an agent can act on ("confirmed product bug", "Create account does not show welcome message", confidence 0.94). After the fix it passed in 29 s for 5.3 credits and the hook let the turn end.

I have not walked Cursor. Its route is `npm install -g @testmuai/kane-cli`, sign in, then `curl -fsSL https://www.testmuai.com/kane-cli-agent/AGENTS.md >> AGENTS.md`, and nothing enforces the check after that, which is the gap the hook closes.

**Missing.** The repo ships a hook for Kiro and none for Claude Code. There is no Claude Code plugin or marketplace listing, no Cursor rules file scoped to UI files instead of 21 KB always on, and no MCP server for hosts and allow-lists that accept only MCP. The agent can't finish sign-in, only open the page and wait for the person. Before sign-in, `kane-cli run … --agent` wrongly exits `1`, the "test failed" code, with no `run_end` (**measured**, 0.10.17).

**Wrong fit.** Not the fast inner loop, since a check took 29 to 85 seconds in my own runs (**measured**), and the docs say 30 seconds to minutes. Nor logic with no screen, or code that may not leave the machine, because runs call TestMu's cloud and upload by default. Nor anyone who will not pay after day 7. The trial is advertised as 10,000 credits for 7 days (my account started with about 1,200), and one hackathon write-up used 1,048 credits in 36 minutes ([dev.to](https://dev.to/mohit_goyal_d1ed585c68889/claude-code-fixed-4-leaks-in-an-app-i-didnt-write-kane-proved-every-fix-21a7)).

---

## Part C. Action plan

### Message

My one line is *Your agent says "done". Make it show you the verdict.*

The proof is my own recorded runs (product page to first verdict in 2 minutes by hand, 2 min 15 s by Claude Code) and a Stop hook that will not let Claude Code finish a UI change without a passing check. Built, tested, and run once by hand with the real Kane CLI, it blocked, caught the planted bug, and let the turn end only after the fix passed.

Some claims I'd avoid. Saying "replaces Playwright" doesn't survive 12.5 million weekly downloads, and "Playwright MCP burns tokens" is shaky when one comparison put it at $0.64 against $0.74 for a CLI rival ([r/ClaudeCode](https://www.reddit.com/r/ClaudeCode/comments/1xsfn3i/agent_browser_vs_playwright_mcp_in_claude_code/)), "ranked #1" comes from a vendor-run benchmark, and "free" only lasts 7 days.

### Where

| # | Place | What I do |
|---|---|---|
| 1 | [r/ClaudeCode](https://www.reddit.com/r/ClaudeCode/) | Answer "how do you verify" threads. One original post in week 2. |
| 2 | [r/ClaudeAI](https://www.reddit.com/r/ClaudeAI/) | Two replies now ([drafts](samples/replies.md)). Showcase thread for the repo. |
| 3 | [r/cursor](https://www.reddit.com/r/cursor/), [r/codex](https://www.reddit.com/r/codex/) | The hook ported to each tool, posted as a how-to |
| 4 | [Show HN](https://news.ycombinator.com/show) | The done-gate repo, with Kane CLI as the checker inside it |
| 5 | X, under [@bcherny](https://x.com/bcherny) and [@ClaudeDevs](https://x.com/ClaudeDevs) posts on hooks | Thread with a 40-second clip |
| 6 | YouTube: [IndyDevDan](https://www.youtube.com/@indydevdan), [Cole Medin](https://www.youtube.com/@ColeMedin) | Send the repo and a 90-second cut. Offer a code for the description. |
| 7 | [awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code), [claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | Submit the hook; package skill and hook as a plugin |
| 8 | [skills.sh](https://skills.sh/) | Rewrite the listing to lead with the "done" problem |
| 9 | [Claude Discord](https://discord.com/invite/6PPFFzqPDZ) | Answer verification questions; share the repo when asked |
| 10 | [dev.to](https://dev.to/) | The blog post |

In all ten I write in first person about my own run, disclose before anything else, and leave no link in a reply unless asked. Each place gets its own source code.

**Samples** (drafts, nothing posted): [blog post](samples/blog-post.md), [X thread](samples/x-thread.md), [Reddit post](samples/reddit-post.md), [two replies](samples/replies.md).

### Try

Posts open with "My agent said done. The button did nothing. Here is the 30-line hook that stops that." They land on the done-gate README: the failing run, then the one command, `npx -y @testmuai/kane-setup --ref <code>`.

**Tracing installs.** Every placement gets a code shaped `channel.community.asset.MMDD`, such as `rd.claudecode.donegate-post.1215`. [tools/ref/ref.py](tools/ref/ref.py) mints it, logs it with the URL it was posted at, and reports installs, logins and login rate per code and per channel. It reads the two events `kane-setup` sends (I read the package): `code` and a per-run `install_id` on install, plus `user_id` once `kane-cli whoami` passes.

It has limits. The trail stops at login, so first runs are reached only by joining `user_id` to run data until the CLI reports the saved `install_id` on its first `run_end`. Most installs carry no code: 35 `kane-setup` downloads last week against 3,949 for the CLI (**measured**; npm counts include CI, so read it as about 1%), since the product page and its "copy the setup prompt" button both install with plain npm. No `--ref` is a dead end, exit `2` in 1.1 s with nothing installed (**measured**), so I'd default it to `direct`. Clicks aren't counted, so I need a short link per code to get click to install.

### Adopt

A solo builder has adopted when they replay a saved test on 3 or more separate days in their first 7 (the trial), at least once from their agent. A team has adopted with saved tests in the repo, a CI workflow running them, and 2 or more accounts running them in one week.

What moves a try to adoption is a first verdict on their own app, the passing run getting saved (the skill offers, I have not seen the terminal offer it), replays cheap enough to leave on, and a trial long enough to form the habit, which 7 days barely is.

A teammate who clones an adopter's repo and asks their agent for a UI change hits the gate, which tells them the setup command with the repo's own `ref.` code (built and tested in the demo).

### Timeline

| Week | What ships | Checkpoint |
|---|---|---|
| 1 | Done-gate repo public, with its `ref.` code. Codes minted. Week-1 baseline for every metric. Ten useful replies with no link. Q1's five fixes sent to the product team. | Events visible per code |
| 2 | Blog post, r/ClaudeCode post, X thread with clip. Submissions to awesome-claude-code, skills.sh, the plugin marketplace. | First ranking of sources |
| 3 | Show HN. Hook ported to Cursor and Codex. Repo sent to two YouTube builders. | Drop the bottom half of sources |
| 4 | Double the top two sources. Publish "what 30 days of installs showed". | Targets below |

In days 31–90 I'd move to segment 2 through repos adopters already changed (PR comment Action, a team recipe, three named case studies), ship the plugin, a Cursor rules file and a post-deploy recipe, and add one creator video and a monthly public note on what the install data showed.

### Targets for day 30

These are starting guesses, reset from the week-1 baseline because I can't see your numbers.

| Metric | Definition | Target | Tracking | Basis |
|---|---|---|---|---|
| Qualified reach | People who see my post inside one of the ten places, or open the repo. X timeline impressions don't count; link clicks do. | 40,000 | View counts per post and repo traffic, logged per code | The two reference threads drew 52 and 66 comments; I have no view counts yet |
| Click to install | Short-link clicks that become a `kane-setup` install event | 8% | Short-link clicks against install events, per code | No baseline exists; nothing is linked with a code today |
| Try rate | Traced installs that reach a first verdict within one hour (Q1's one number, for my codes) | 45% | First-run join. Until it ships: login rate from `ref.py report` | Unknown today; setup ends at sign-in |
| Agent share | First runs tagged with an agent name | 60% | `KANE_CLI_USER_AGENT`, which the skill sets | My posts target agent users |
| Adoption rate | Activated users (Q1 definition) who meet the solo definition | 12% | Saved-test replays per `user_id`, week 2 and 3 cohorts | A guess |
| Organic mentions | Posts on X and Reddit naming Kane CLI, by people with no tie to TestMu or me | 5 a week by week 4 | Saved searches, hand-checked weekly | A 12 December search found almost only hackathon and staff posts |
| Referred installs | Traced installs whose code starts `ref.` | 5% | `ref.py report` | The code ships in week 1 |

In counts, 400 traced installs against roughly 150 a month today (35 `kane-setup` downloads a week), 180 first verdicts and about 20 adopters.

### What I need from you

1. Read access to setup events by code, and to run and replay events by `user_id`.
2. Two small product changes, the first-run join and `--ref` defaulting to `direct`.
3. A short link per code on your domain.
4. The plugin submitted under the vendor's name.
5. Thirty-day credit codes for people who save a test in week one.
6. A clear line on what I may post under my own name, and an engineer who answers in public threads.
