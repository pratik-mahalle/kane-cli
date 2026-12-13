# Two replies to real threads

*Drafts, posted as myself. Not posted. Written to match how I reply on Reddit.*

*Status: the numbers come from one run of the hook with the real checker, in which I played the agent myself (`evidence/dry-run-gate/`), and from my recordings. Both threads were read through a data API on 12 December; open each before replying, because a reply that repeats an existing answer should not be posted. Neither reply carries a link unless someone asks.*

---

## Reply 1

**Thread:** [How do you stop Claude Code saying "done" when it isn't?](https://www.reddit.com/r/ClaudeAI/comments/1yg0eze/how_do_you_stop_claude_code_saying_done_when_it/) (r/ClaudeAI, 8 Dec 2026, 52 comments)

**What the poster asked:** whether a second agent that clicks through the app and sends Claude back until it works would help, or just burn tokens.

**Reply:**

it helps, but only if it's a gate and not an instruction. "verify in the browser" in CLAUDE.md gets skipped. a Stop hook runs when the agent tries to end its turn and can send it back, that's the part that made it stick for me (claude overrides it after 8 blocks in a row, so it's not a wall)

on tokens, it depends on what the checker hands back. if the second agent dumps its whole browsing session into context then yeah it burns. mine runs outside claude's context and returns one line, pass or fail plus a sentence. on a planted bug it took two checks, a fail in 85s that pretty much named the bug, then a pass in 29s after the fix. ~22 credits total and nothing extra in claude's context

where it doesn't help: anything without a screen, and small css tweaks where a screenshot is faster

context: i tried this with Kane CLI for a job application at the company that makes it, works the same with a playwright test. happy to share the hook if useful

---

## Reply 2

**Thread:** [How do I get Claude to actually open my app, use it …](https://www.reddit.com/r/ClaudeAI/comments/1ygmgpn/how_do_i_get_claude_to_actually_open_my_app_use/) (r/ClaudeAI, 9 Dec 2026, 22 comments)

**What the poster asked:** how to have Claude test a UX flow by using the app, and get a structured report with screenshots.

**Reply:**

few options, depends how much setup you want

-> chrome devtools mcp or playwright mcp. claude drives the browser itself, good for poking around, but the report is whatever claude decides to write

-> have claude write a playwright script and run it. repeatable, traces and screenshots on disk, but now you maintain selectors

-> a cli that takes the flow as a sentence and gives back a verdict. i've only tried Kane CLI (evaluated it for a job application at the company that makes it, so weigh that). something like `kane-cli run "Go to http://localhost:3000, sign up with a test email, and verify the welcome screen shows the email" --agent`. it drives chrome outside claude's context and returns pass/fail, a one line summary and an evidence pack with a screenshot per step. on a fail it also gave me a bug title, severity and where to look, which is pretty close to the structured report you're describing

downsides of the last one: you need an account, the install was 423 MB in a clean container, a check took 29-85s for me, and it's paid after the trial

whichever you pick, put what "worked" means in the sentence itself (...and verify X is shown). without that part it can only fail if the page doesn't load
