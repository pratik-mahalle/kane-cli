# X thread (6 posts)

*Draft, posted as myself. Not posted. Written to match how I post on X.*

*Status: install numbers, recorded times and the exit-code trap are measured. Post 4 is the hook loop as I ran it once with the real Kane CLI, playing the agent myself (`evidence/dry-run-gate/`); before posting, run it with Claude Code driving and rewrite if it differs. Post 1 needs a short clip cut from that run.*

**1/**
my coding agent kept telling me UI changes were done. then i'd click the button and nothing happened

so i made a small Stop hook for Claude Code that won't let it say done until a real browser clicks through it

(tried the checker, Kane CLI, for a job application at TestMu AI)

**2/**
the setup: signup page, one planted bug. click handler is bound to #signup-btn, the button's id is #signup. code looks fine, nothing happens on click

task for the agent: rename the button to "Create account" and make sure signup still works

**3/**
the hook runs every time the agent tries to end its turn

-> did any UI file change?
-> is there a passing check for exactly this change?

if not, it blocks and tells the agent which command to run

**4/**
played the agent once myself to test it. rename, leave the bug, try to stop

blocked. ran the check: failed in 85s, "leaves the beta form on screen instead of showing the welcome message", tagged as a confirmed product bug

fixed the id, passed in 29s. only then it let me stop

**5/**
numbers from my mac:
-> npm install 11s
-> sign in ~15s (account already made)
-> first pass 2 min after landing on the product page
-> claude code from the setup prompt: 2m15s, i stepped in twice

one trap: before sign in it exits 1 (test failed), not 2 (setup)

**6/**
the hook works with any checker that returns pass or fail, swap one line if you prefer playwright

https://github.com/pratik-mahalle/kane-cli/tree/main/demo/done-gate

still experimenting with this, let's see where it goes
