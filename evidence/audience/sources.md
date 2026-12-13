# Audience evidence: sources and how each was obtained

Gathered on 12 December 2026 by a research agent (Claude Code sub-agent) using web search, public APIs and a Reddit data provider. "Checked" means I re-fetched the item myself on 13 December through its public API. Everything else is as the agent reported it and should be opened before it is relied on. Counts are as of 12 December.

## Pain, in users' words

| Source | Date | Quote or fact | Status |
|---|---|---|---|
| [anthropics/claude-code#38948](https://github.com/anthropics/claude-code/issues/38948) | 2026-03-25 | "Claude Code consistently claims UI features "work" based on API/curl tests and code reading, without ever opening the actual application to verify visually." | Checked |
| [Show HN: ProofShot](https://news.ycombinator.com/item?id=47499672) | 2026 | 161 points, 106 comments. "the agent writes code but never sees what it actually looks like in the browser." | Checked |
| [r/ClaudeAI](https://www.reddit.com/r/ClaudeAI/comments/1yg0eze/how_do_you_stop_claude_code_saying_done_when_it/) | 2026-12-08 | "Claude often says a task is done, then I test it and it's broken. I end up being the QA for my own agent." 52 comments. | Agent, via data API |
| [r/ClaudeCode](https://www.reddit.com/r/ClaudeCode/comments/1wdgt78/how_are_you_verifying_claude_codes_changes/) | 2026-09-11 | "I still don't really trust "done" until I open the app myself and click through the flow." 66 comments. | Agent, via data API |
| [r/ClaudeAI](https://www.reddit.com/r/ClaudeAI/comments/1ygmgpn/how_do_i_get_claude_to_actually_open_my_app_use/) | 2026-12-09 | Asks how to make Claude use the app and return a structured report with screenshots. 22 comments. | Agent, via data API |
| [r/vibecoding](https://www.reddit.com/r/vibecoding/comments/1ui4nwm/all_my_tests_passed_the_app_was_completely_broken/) | 2026 | "Green tests. Dead app. I caught it by pure luck." | Agent, via data API |
| [r/codex](https://www.reddit.com/r/codex/comments/1vegmzs/codex_passed_every_test_it_still_nearly_turned_my/) | 2026 | "I was one browser check away from shipping a paywall that sent new visitors nowhere." | Agent, via data API |
| [r/cursor](https://www.reddit.com/r/cursor/comments/1vjygqy/cursor_told_me_the_feature_was_done_it_wasnt_no/) | 2026-08-09 | "They succeeded at the wrong thing" | Agent, via data API |
| anthropics/claude-code issues #29564, #39645, #72480, #64212 | 2026 | Further reports of work declared done without verification | Agent |

## What they use today

| Item | Count | Source | Status |
|---|---|---|---|
| "playwright" plugin installs | 319,887 | [claude.com/marketplace/plugins](https://claude.com/marketplace/plugins) | Agent |
| Chrome DevTools MCP plugin installs | 102,569 | Same | Agent |
| `@playwright/mcp` npm downloads, 5–11 Dec | 12,559,550 | npm API | Checked ([file](../public-data/npm-last-week.tsv)) |
| Playwright MCP against a CLI rival, cost per task | $0.64 against $0.74 | [r/ClaudeCode](https://www.reddit.com/r/ClaudeCode/comments/1xsfn3i/agent_browser_vs_playwright_mcp_in_claude_code/) | Agent, via data API |
| "CLAUDE.md is a suggestion, a hook is a lock." / "Then you're QA for two agents." | | Reddit threads on verification | Agent, via data API |

## Where Kane CLI is and is not listed

| Place | Finding | Status |
|---|---|---|
| [skills.sh](https://skills.sh/) | `kane-cli` listed, 9 installs | Agent |
| Anthropic plugin marketplace, [claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | Not listed | Agent |
| [awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code) | Not listed. 59,937 stars (stars checked). Outside PRs are not accepted. | Agent; stars checked |

## Reception of earlier Kane CLI posts

| Source | Finding | Status |
|---|---|---|
| [r/Playwright](https://www.reddit.com/r/Playwright/comments/1xw3uhd/playwright_cli_vs_playwright_mcp/) | A reply: "It really feels like a bot, not an actual person with a problem." | Agent, via data API |
| [r/AI_Agents](https://www.reddit.com/r/AI_Agents/comments/1ujo0it/your_coding_agent_says_done_it_never_actually/) | Staff post opening with a disclosure; replies argued the substance | Agent, via data API |
| r/Everything_QA | "Fake reviews, a lot of marketing." | Agent, via data API |
| [dev.to hackathon write-up](https://dev.to/mohit_goyal_d1ed585c68889/claude-code-fixed-4-leaks-in-an-app-i-didnt-write-kane-proved-every-fix-21a7) | "36 minutes, 1048 Kane credits" | Agent |

## Community sizes (members, as reported)

r/ClaudeAI 1,361,416 · r/ClaudeCode 533,296 · r/AI_Agents 502,613 · r/vibecoding 415,282 · r/codex 242,747 · r/cursor 163,057 · Claude Discord 146,745. Status: agent.

## Not verified at all

No X posts. No subreddit rules pages. No newsletters.
