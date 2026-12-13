# Video script

Speak-along lines for the four recordings. Keep [RUNBOOK.md](RUNBOOK.md) open next to it for the exact commands.

How to use it:

- **Do** is what your hands do. **Say** is what you say out loud, roughly; your own words are fine.
- Lines in `[brackets]` are yours to fill in on the spot with what you actually see. Do not guess them beforehand. These are the moments the reviewers care about most.
- Do not practise recording 1 first. It only counts as a first run once. Read this script, not the product.
- If something breaks: say what broke, type `i <what you did>` in the stopwatch, and carry on. Do not cut it out.

---

## Recording 1. A person, from the product page (~10 min)

| # | Do | Say |
|---|----|-----|
| 0 | Screen shows browser + two terminal panes. Left pane: `tools/stopwatch.sh human-npm` | "This is a Mac that has never had Kane CLI on it. I'm going to go from the product page to a first test verdict as a new user would, and time every step. The left pane is a stopwatch I wrote; it saves the timings to a file." |
| 1 | Open testmuai.com/kane-cli | "I'm starting where most people start, the product page. I'm looking for how to install it." `[Where you found the command, how long it took, anything confusing]` |
| 2 | Paste `npm install -g @testmuai/kane-cli` in the right pane, press Enter in the stopwatch at the same moment | "Installing with npm. Stopwatch starts now." |
| 3 | Wait for install. Then try to work out the next step **without** the runbook | "It's installed. Now, what would I do next?" `[What the terminal printed. Did it tell you what to do next? Where did you find the next command?]` |
| 4 | `kane-cli login`, create the account in the browser | "I'm signing in. I don't have an account, so I'll create one." `[Which option was preselected? Did the browser open? Anything you had to work out?]` |
| 5 | After sign-in, pause on the terminal | "This is what it shows right after sign-in." `[Read out what it says. Does it suggest a first test?]` |
| 6 | Paste the full first run command from RUNBOOK.md step 5 (it must include the `https://ecommerce-playground…` URL) | "Now my first test, in plain English, against the public playground site." |
| 7 | Watch it run | `[Narrate briefly: what is on screen, how long before something happens]` |
| 8 | Verdict on screen. `echo $?` then `kane-cli balance` | "That's the verdict: `[pass/fail]`. Exit code `[n]`. And it cost `[n]` credits." |
| 9 | Type `save` in the stopwatch. Run the `--name playground-search` command | "Did it offer to save that test? `[yes/no]`. I'll try saving one by naming it." |
| 10 | Type `replay` in the stopwatch. Run the `testmd run` command | "Now replaying the saved test, which is what a returning user would do." `[Did the path work? If not, say how you found the right one]` |
| 11 | `kane-cli balance` | "Replay cost `[n]` credits." |
| 12 | `q` + Enter in the stopwatch | "Stopping the clock. Total time from install to first verdict: `[read it off the stopwatch]`. The biggest friction was `[one sentence]`." |

Then stop. Don't run the reset yet; tell me in chat.

---

## Recording 2. Claude Code sets it up (~10 min)

Do the reset from the runbook off camera first.

| # | Do | Say |
|---|----|-----|
| 0 | Left pane: `tools/stopwatch.sh agent-claude` | "Same machine, cleaned. I have an account now, but I'm signed out. This time a coding agent does the setup, and I only step in when it asks me." |
| 1 | Product page → **Copy the setup prompt** | "The product page has a prompt for agents. Copying it." `[Was it easy to find?]` |
| 2 | Right pane: the `cd demo/done-gate && git init … && claude` line | "Opening Claude Code in a small demo app." |
| 3 | Paste the prompt, Enter in the stopwatch at the same moment | "Handing it over. Clock starts." |
| 4 | Each time you approve, sign in, or answer: type `i <what>` in the stopwatch | "It needs me here: `[what it asked]`." (Say this every time.) |
| 5 | Agent reports a verdict. `q` in the stopwatch | "It reports `[pass/fail]`. I stepped in `[n]` times. Time to first verdict `[read it off]`. Compared with doing it myself: `[one sentence]`." |

---

## Recordings 3 and 4

The full word-for-word script, with prepared lines for whatever the agent does, is in [SCRIPT-3-and-4.md](SCRIPT-3-and-4.md).

---

## After each recording

Save the video in `recordings/` as `1-human-npm`, `2-agent-claude`, `3-gate-claude`, `4-agent-cursor`, then tell me in chat. I'll read the timings and fill the documents.
