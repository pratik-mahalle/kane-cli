# Kane CLI activation and adoption: GTM Engineer assignment

This is my submission for the Kane CLI assignment. There is one document per question, and around them everything I built and measured to write those documents, because I wanted every claim in them to point at something I actually ran.

| | |
|---|---|
| **Question 1** | [Q1-activation-plan.md](Q1-activation-plan.md): journey map, funnel, my timed numbers, ranking, top five changes, learning path, definitions |
| **Question 2** | [Q2-marketing-plan.md](Q2-marketing-plan.md): audience, where Kane CLI plugs in, 30-day action plan with targets |
| Samples | [blog post](samples/blog-post.md), [X thread](samples/x-thread.md), [Reddit post](samples/reddit-post.md), [two replies](samples/replies.md). All drafts, nothing posted. |
| Working piece | [demo/done-gate](demo/done-gate/): a Claude Code Stop hook that will not let the agent say "done" on a UI change until Kane CLI passes |
| Tools | [tools/clean-room](tools/clean-room/) (every install route in a fresh container), [tools/stopwatch.sh](tools/stopwatch.sh) (stamps each funnel stage during a recorded run), [tools/ref/ref.py](tools/ref/ref.py) (mints `--ref` codes and reports the funnel per source) |
| Evidence | [evidence/](evidence/): raw logs and public numbers behind every "measured" claim |
| Recordings | Two screen recordings, me and Claude Code, each from the product page to a first verdict. [recordings/NOTES.md](recordings/NOTES.md) has the timelines and what they showed. |

## Three findings to start the call with

**1. Sign-in takes 15 seconds on a Mac, and breaks inside an agent and on machines without a browser.** On my Mac, `kane-cli login` went straight to the browser and I was back in the terminal in about 15 seconds ([recording 1](recordings/NOTES.md)). Inside Claude Code it went differently. The agent told me to run `! kane-cli login` from the chat, and that refused to run because there is no terminal there and the CLI does not fall back to the browser, so it cost me a step-in ([recording 2](recordings/NOTES.md)). In a clean Linux container, ARM or x64, `kane-cli login --oauth` crashes with `spawn xdg-open ENOENT` and prints no URL, and the plain login screen there preselects "Basic Auth", which needs an access key a new user does not have ([log](evidence/clean-room/tty__node_22-bookworm.log)).

**2. Before sign-in, a run exits with the "test failed" code.** `kane-cli run … --agent` prints a plain sentence, no `run_end` line, and exits `1`, while the documented code for setup problems is `2`. A coding agent that follows the contract will conclude that the app is broken ([log](evidence/clean-room/unauth__node_22-bookworm.log)).

**3. The source code on the setup command reaches about 1% of installs, and its events stop at login.** Last week `kane-setup` had 35 downloads against 3,949 for `kane-cli`, the product page's own "copy the setup prompt" button installs with plain npm, and the usage events the CLI builds locally have no source field ([numbers](evidence/public-data/npm-last-week.tsv), [events](evidence/clean-room/state-after-first-commands.log)).

## Status

**Measured and tested (13 December 2026)**

| What | Where |
|---|---|
| Time to install on 11 routes, each in a brand-new container (one run each, Linux ARM) | [evidence/clean-room/README.md](evidence/clean-room/README.md) |
| What the first commands do before sign-in, with and without a terminal attached | Same folder |
| What the one-command setup does with its login step left in | Same folder |
| The files and usage events the CLI writes on first use | [state-after-first-commands.log](evidence/clean-room/state-after-first-commands.log) |
| Public npm and GitHub numbers | [evidence/public-data/](evidence/public-data/) |
| The exact prompt the product page's "copy the setup prompt" button copies | [evidence/public-data/setup-prompt.txt](evidence/public-data/setup-prompt.txt) |
| The Stop hook, ten checks, against a stand-in checker | `bash demo/done-gate/test/gate.test.sh` |
| Two screen-recorded journeys on my Mac: me (product page → first verdict in 2 min 0 s) and Claude Code from the setup prompt (2 min 15 s, 2 step-ins) | [recordings/NOTES.md](recordings/NOTES.md), videos in [recordings/](recordings/) |
| My very first install and two runs, timed from the CLI's own files | [evidence/first-run/README.md](evidence/first-run/README.md) |
| The done-gate loop with the real Kane CLI, run by hand: block → fail on the planted bug → fix → pass → allow | [evidence/dry-run-gate/README.md](evidence/dry-run-gate/README.md) |
| The stopwatch and the ref tool | `bash tools/stopwatch.selftest.sh`, `python3 tools/ref/ref.py selftest` |

**Not done yet**

| What | Why | Next step |
|---|---|---|
| An agent hitting the done-gate on its own, on video, and the same in Cursor | I dropped recordings 3 and 4 and proved the loop by hand with the real Kane CLI instead | Record it if there is time before the call; the steps are in [recordings/RUNBOOK.md](recordings/RUNBOOK.md) |
| The onboarding emails and anything taught in the dashboard | They arrive after sign-up | Log what arrives in the first 7 days into Q1 section 5 |
| Windows and Homebrew | I don't have a Windows machine, and Homebrew would have dirtied the Mac before the recording | Walk each with the same stopwatch |
| Re-reading the Reddit threads in a browser | Reddit blocks automated readers, so the quotes came through a data API on 12 December | Open each link before the call. Sources and their status: [evidence/audience/sources.md](evidence/audience/sources.md) |
| The samples' story of the planted-bug session | The numbers are real, from the by-hand run, but I played the agent's part and the samples say so | Re-word once an agent does it on video |

## Reproduce my numbers

You need Docker. Each route runs in a new container and takes about 70 seconds.

```bash
tools/clean-room/run-all.sh
```

One route:

```bash
tools/clean-room/run-all.sh edge@node:22-bookworm
```

## AI tools I used, and for what

The brief asks for this, so here it is plainly. I used AI for research and for coding, and as a writing assistant. The work itself is mine: what to measure and why, running Kane CLI on my own machine, the recordings, the calls on what to rank first and what to recommend, and the final read of every document before sending it.

- **Research.** Claude Code in the Claude desktop app, with research sub-agents, read the Kane CLI repo, docs and website, gathered the audience evidence (Reddit, Hacker News, GitHub issues, npm counts) and listed where the docs disagree. Firecrawl and Exa fetched public pages, and a Reddit data provider pulled the threads, because Reddit blocks direct fetching.
- **Coding.** Claude Code wrote the container walks, the stopwatch, the ref tool and the done-gate hook, each with a test you can run yourself (commands in the Status table above). It also ran the container walks and the one by-hand pass through the done-gate loop on my signed-in account.
- **Writing and checking.** Claude Code helped me turn my measurements into the two documents and the samples, and helped edit them to read the way I write. A separate review sub-agent compared every claim with the evidence files, which led to re-running the sign-in tests and cutting claims I could not back up. Claude Code also read my two videos frame by frame to draft the timelines in recordings/NOTES.md, which I check against the videos.
- **Mine, not a tool's.** The account and sign-in, my first runs and both recorded journeys on my Mac, the judgement calls in Q1 and Q2, and signing off on everything here.

Nothing in this folder was posted anywhere, and no account was created by a tool.
