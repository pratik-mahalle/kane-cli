# My first two runs on the Mac (13 December 2026, not screen-recorded)

What Kane CLI 0.10.17 did on my Mac after I installed it with npm and signed in. The times come from the files the CLI wrote (`~/.testmuai/kaneai/`) and its own log (`tui.log`), not from the stopwatch, which was not running. Times are UTC. My username, org and user IDs and share links are left out.

## Timeline

| UTC | What happened | Source |
|---|---|---|
| 19:04:27 | `npm install -g @testmuai/kane-cli` finished (0.10.17) | mtime of the global package folder |
| 19:05:41 | First `kane-cli` command: `~/.testmuai` created | folder mtime |
| 19:06:28 | Signed in (credentials saved) | `config.json` mtime |
| 19:07:36 | First run started | `session.json` |
| 19:08:43 | **First verdict: passed** (29.5 s run, 14.88 credits) | `tui.log` `RUN 0 END` |
| 19:09:27 | Session ended, test saved to my repo, thumbs-up feedback sent | `tui.log` |
| 19:10:39 → 19:10:58 | Second run, `kane-cli run "specly.xyz"`: passed, 2 steps, 14.0 s, 10.59 credits | `tui.log`, terminal |

**Install finished → first verdict: 4 min 16 s. Install finished → signed in: 2 min 1 s.** The npm start time was not captured, so time to install is still missing.

## What I saw that the docs did not tell me

1. **An objective without a URL passed on a site I never named in it.** My first objective was the literal text `..search box is visible` (I pasted a shortened line from my own script). The CLI classified it `target: "ambiguous", confidence: 0.15, warned: false`, navigated to specly.xyz (not in the command; the log does not say why it chose it), found a search box there and reported **passed**. A 0.15-confidence objective should warn or ask for a URL, not pass. For an agent this is a false green.
2. **That run was saved as a reusable test with no URL in it.** It wrote `.testmuai/tests/2026-12-13T19-08-43_test.md` into the folder I ran it from. The whole test body is `..search box is visible`. Replaying it checks whatever page is open. Saved tests are named by timestamp, not by what they check.
3. **"Ephemeral" still creates a test case in the cloud.** The second run's header said `session ephemeral · use /name <name> to persist this session`, yet the log shows `ATM_CREATE_OK Test created` and `PIPELINE_FINALIZE_OK Test finalized`, and the terminal printed a Test Manager link and a share link. "Ephemeral" means "not saved locally", which is not what the word says.
4. **The links go to the old brand.** Share link and test case are on `test-manager.lambdatest.com`. The run header says `KaneAI CLI │ v16-alpha`; npm says 0.10.17. Three names for one product in one screen.
5. **"Skill update available: not installed → 0.1.4".** The first line of every run calls a missing skill an "update", and offers 0.1.4 while npm has 0.1.8.
6. **Long links wrap in the terminal**, so the visible URL is split across lines. The link itself is clickable; selecting the text to copy it gets a broken URL.
7. **Every run exports Playwright Python by default** (`code_export.enabled: true, language: python`) into `~/.testmuai/kaneai/sessions/<id>/code-export/`: `test.py`, `requirements.txt`, `.env.example`. Nobody told me it exists; it is a strong "what next" that is never suggested.
8. **`hints_enabled: true`** is the default in `tui-config.json`. The default URL is `https://kaneai-playground.lambdatest.io`, not the e-commerce playground the docs' examples use.
9. **A CRM event fires on session end**: `CRM_EVENT_SENT … "event":"kaneCliSessionCompleted"`. So a "session completed" signal already exists for the funnel; whether it carries pass/fail or a source code is not visible.
10. **Cost.** 14.88 credits for a 3-step check, 10.59 for a 2-step one. My account started with about 1,200 credits (see [recordings/NOTES.md](../../recordings/NOTES.md)), not the 10,000 the product's llms.txt states: about 70–110 such runs.
