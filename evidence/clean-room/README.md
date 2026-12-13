# Clean-room walks

Each row ran in a brand-new container on 13 December 2026 (Docker on an Apple M4 Mac, linux/arm64, home broadband). `tools/clean-room/walk.sh` is the script that ran inside; `run-all.sh` started the containers. `DO_NOT_TRACK=1` was set so these walks did not send setup events under a made-up source code.

| Route | Image | Timed steps | Raw log |
|---|---|---|---|
| npm | `node:22-bookworm` | install 71.9s (exit 0), version 0.3s (exit 0) | [npm__node_22-bookworm.log](npm__node_22-bookworm.log) |
| script | `node:22-bookworm` | install 71.2s (exit 0), version 0.4s (exit 0) | [script__node_22-bookworm.log](script__node_22-bookworm.log) |
| npx | `node:22-bookworm` | version 68.2s (exit 0) | [npx__node_22-bookworm.log](npx__node_22-bookworm.log) |
| setup | `node:22-bookworm` | install 70.9s (exit 0), version 0.3s (exit 0) | [setup__node_22-bookworm.log](setup__node_22-bookworm.log) |
| setup-noref | `node:22-bookworm` | setup 1.1s (exit 2) | [setup-noref__node_22-bookworm.log](setup-noref__node_22-bookworm.log) |
| skill | `node:22-bookworm` | skill 1.0s (exit 0) | [skill__node_22-bookworm.log](skill__node_22-bookworm.log) |
| yarn | `node:22-bookworm` | install 297.2s (exit 0), version 0.4s (exit 0) | [yarn__node_22-bookworm.log](yarn__node_22-bookworm.log) |
| pnpm | `node:22-bookworm` | install 61.7s (exit 0), version 0.3s (exit 0), whoami 0.4s (exit 1), run-agent 0.4s (exit 1) | [pnpm__node_22-bookworm.log](pnpm__node_22-bookworm.log) |
| npm | `node:22-alpine` | install 66.0s (exit 0), version 1.0s (exit 0) | [npm__node_22-alpine.log](npm__node_22-alpine.log) |
| npm | `node:18-bookworm-slim` | install 65.8s (exit 0), version 0.3s (exit 0) | [npm__node_18-bookworm-slim.log](npm__node_18-bookworm-slim.log) |
| setup | `node:18-bookworm-slim` | install 70.2s (exit 0), version 0.2s (exit 0) | [setup__node_18-bookworm-slim.log](setup__node_18-bookworm-slim.log) |
| unauth | `node:22-bookworm` | whoami 0.4s (exit 1), run-plain 0.3s (exit 1), run-agent 0.2s (exit 1), noargs 0.2s (exit 1), balance 0.2s (exit 2), help 0.2s (exit 0) | [unauth__node_22-bookworm.log](unauth__node_22-bookworm.log) |
| edge | `node:22-bookworm` | bare-objective 0.4s (exit 2), login-noninteractive 0.3s (exit 1), login-oauth 0.8s (exit 1), login-badkey 1.4s (exit 1), tui 0.3s (exit 1), doctor 0.2s (exit 2), install-skill 2.1s (exit 0) | [edge__node_22-bookworm.log](edge__node_22-bookworm.log) |

Added after review, each with a terminal attached (a pty from `script` or Python's `pty`). Their `exit=` values belong to my wrapper, not to kane-cli, and their times include my wrapper's timeouts.

| Route | Platform | What it shows | Raw log |
|---|---|---|---|
| tty | linux/arm64 | `login --oauth` crashes (`spawn xdg-open ENOENT`); `login` and bare `kane-cli` open a Login screen with "Basic Auth" preselected; `run` shows a "Recording" box and nothing more in 30 s | [tty__node_22-bookworm.log](tty__node_22-bookworm.log) |
| tty | linux/amd64, emulated | Same crash, same order of events | [tty__node_22-bookworm__linux-amd64.log](tty__node_22-bookworm__linux-amd64.log) |
| setup-login | linux/arm64 | `kane-setup` without `--skip-login` stops on a status-bar question `[Y/n]`; my wrapper did not answer and timed out at 200 s | [setup-login__node_22-bookworm.log](setup-login__node_22-bookworm.log) |
| setup-answer | linux/arm64 | Same, answering "n" (question appeared at 29 s): prints `Logging in to Kane` and starts `kane-cli login`; stopped there after 25 s without output | [setup-answer__node_22-bookworm__linux-arm64.log](setup-answer__node_22-bookworm__linux-arm64.log) |

Other files: [help-0.10.17.txt](help-0.10.17.txt) is the full `kane-cli --help`. [state-after-first-commands.log](state-after-first-commands.log) shows the files and usage events the CLI writes before sign-in.

Known flaws in these walks:

- One run per route. I did not repeat them to get a spread.
- The Alpine row works only after a warning that the bundled runtime failed and system Node was used. The Node 18 npm row prints three "unsupported engine" warnings and a certificate-directory message. Both are in the logs.
- Nothing here is signed in, so nothing after sign-in is covered.
- A first attempt at the terminal-attached walk hung on my own wrapper (a background `timeout` cannot stop a job that reads the terminal). It was stopped and re-run with `timeout --foreground`; only the re-run is kept.
- Linux ARM in a container, not macOS. Install times on the Mac itself may differ.
- The yarn log has garbage after the version check, because I edited the script while that container was running. The install and version lines above it are valid.
- The first pnpm attempt failed on my own PATH mistake and was re-run; only the re-run is kept.
