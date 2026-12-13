# I Stopped Letting Claude Code Say "Done" Until a Real Browser Agreed

*Draft for dev.to / Medium, posted as myself. Not posted. Written to match my earlier posts on those sites.*

*Status: every number here is from my own runs: the clean-container installs (`evidence/clean-room/`), two screen recordings on my Mac (`recordings/NOTES.md`), and one run of the hook with the real Kane CLI in which I played the agent myself (`evidence/dry-run-gate/`). Before posting, run the same loop with Claude Code driving, and rewrite the "lock" section if it goes differently.*

---

Most of the UI bugs I shipped this year came from a coding agent that edited the right file, ran the build, read its own diff and told me the change was done, and I only found out it wasn't when I clicked the button myself. Someone on r/ClaudeAI put it better than I could: "I end up being the QA for my own agent."

So I wanted to know how long it takes to get a tool that actually clicks the button onto a fresh laptop, and whether I can make the agent unable to skip it.

Context first: I tried Kane CLI as part of a job application at TestMu AI, the company that makes it. Nobody there has read this, and I list what I didn't like.

## Getting it running

Kane CLI takes a sentence, drives a real Chrome and gives back pass or fail with screenshots. I wiped it from my Mac and recorded myself going from the product page to a first result. The npm install took 11 seconds, signing in about 15 because I already had an account, and the first pass showed up two minutes after I landed on the page. In a clean Linux container the same install took 72 seconds and 423 MB.

Then I pasted the product page's setup prompt into Claude Code. It installed the CLI and the skill by itself, and even read the installer's source before running it, which I liked. Then it told me to sign in with `! kane-cli login` from inside the chat, and that failed, because the `!` prefix doesn't give the command a terminal and the CLI doesn't fall back to the browser. The `--oauth` version worked, and the first pass came 2 minutes 15 seconds after I pasted the prompt, with me stepping in twice.

![Claude Code reporting a Kane CLI pass on the e-commerce playground after setup, and saving the rule to check UI changes before calling them done](images/claude-code-setup-pass.png)
*Claude Code after setup: a pass, and a promise to check every UI change from now on.*

## A bug that looks finished

I made a tiny signup page with one planted bug: the click handler is bound to `#signup-btn`, and the button's id is `#signup`. Nothing happens when you click. The task for the agent was to rename the button to "Create account" and make sure signup still works, a change that looks finished right after the rename.

## Putting a lock on "done"

"Always verify in the browser" in `CLAUDE.md` is a request, and a confident agent skips requests. A Stop hook is different, because Claude Code runs it every time the agent tries to end its turn and the hook is allowed to say no. Claude Code overrides it after eight blocks in a row, so it is a nudge, not a wall, but it is a lot harder to skip than a line of text. Mine is about 30 lines of bash, and the loop looks like this:

![Diagram of the done-gate loop: the agent edits UI files and tries to end its turn, the Stop hook checks for a passing verdict for those exact changes, and if there is none it blocks, Kane CLI runs the check in headless Chrome, and the verdict is saved before the agent tries again](images/done-gate-loop.png)

Before handing it to an agent, I played the agent once: renamed the button, left the bug and tried to finish. The hook sent me back, so I ran the check:

```bash
scripts/kane-verify.sh "Go to http://localhost:5173, type a@b.test in the Email field, click the 'Create account' button, and verify the page shows 'Welcome, a@b.test'"
```

It came back failed after 85 seconds and 16.7 credits: "Creating an account with a@b.test leaves the beta form on screen instead of showing the requested welcome message." What surprised me is how much came with that one failure: it was tagged a confirmed product bug with 0.94 confidence, had a bug title and a hint of where to look, and said the test steps were fine, so the app was at fault and not the check. I fixed the id, ran it again, it passed in 29 seconds for 5.3 credits, and only then did the hook let the turn end.

## What I didn't like

It is slow for small things, a check took 29 to 85 seconds, so it is for flows rather than padding. Before sign-in, a run exits 1, the code for a failed test, so my wrapper treats a missing result line as a setup problem. My very first objective was a half-pasted sentence with no URL in it, the CLI rated it 0.15 confidence and still passed it on a site I hadn't named. And the site says the trial is 10,000 credits, while my account started with about 1,200.

## Would I use it?

Yes, for flows, with the hook in front of it. The hook proves a check passed, not that it was the right check, since the agent writes the sentence, so I still read the verdict line. My conclusion is that "done" should be something an agent has to earn, and a browser is a better judge of that than the agent's own diff.

The hook, the wrapper and the buggy page are in https://github.com/pratik-mahalle/kane-cli/tree/main/demo/done-gate. One command sets up the CLI and the skill:

```bash
npx -y @testmuai/kane-setup --ref blog.devto.donegate.1215
```

Thank you for reading!
