# Reddit post for r/ClaudeCode

*Draft, posted as myself. Not posted. Written to match how I post on Reddit.*

*Status: the hook, its rules and the numbers are measured. The planted-bug paragraph is the loop I ran once with the real Kane CLI, playing the agent myself, and it says so; before posting, run it with Claude Code driving and rewrite if it differs. Read the subreddit's current rules on tool posts before posting; I could not open them.*

**Title:** made a stop hook that won't let claude code say "done" on a UI change until a browser clicks through it

**Body:**

kept hitting the same thing. claude code edits the component, runs the build, reads its own diff and says done. then i open the page and the button does nothing. i had "always verify in the browser" in CLAUDE.md but it skips that when it's confident

so i wrote a Stop hook, around 30 lines of bash. every time the agent tries to end its turn it checks if any UI files changed, fingerprints them, and looks for a passing browser check saved against that exact fingerprint. no pass, it blocks and tells the agent the command to run. edit one more line after a pass and it asks again

tried it on a signup page with a planted bug (click handler on the wrong id), playing the agent myself once: rename the button, leave the bug, try to stop. got blocked, the check failed in 85s with "leaves the beta form on screen instead of showing the welcome message", fixed the id, passed in 29s, then it let the turn end. want to try it with claude driving next

few things i learned building it:

- never block on something the agent can't fix. if the checker isn't signed in or chrome is missing it lets the turn end and prints UNVERIFIED, otherwise you burn the 8 blocks claude allows in a row
- don't trust the checker's exit code alone. kane cli exits 1 when you're not signed in, same as a failed test, so i treat "no result line" as a setup error
- it proves a check passed, not that it was the right check. the agent writes the sentence, so i still read the verdict

the checker here is Kane CLI. full disclosure, i tried it for a job application at the company that makes it, nobody there reviewed this. the hook only reads a status from a json file though, so you can swap in playwright or whatever you use

repo: https://github.com/pratik-mahalle/kane-cli/tree/main/demo/done-gate

curious what others use as the condition for "done", especially for changes that don't have a screen
