# Public numbers

Counted on 12 and 13 December 2026 from public sources. No TestMu AI internal data.

| File | What | Source |
|---|---|---|
| `npm-last-week.tsv` | Downloads, 5 to 11 December, for the CLI, the setup command, the skill, each platform package and `@playwright/mcp` | `api.npmjs.org/downloads/point/last-week/<package>` |
| `npm-kane-setup-daily.json` | `@testmuai/kane-setup` downloads per day since its first release | `api.npmjs.org/downloads/range/last-month/…` |
| `npm-kane-cli-latest.json` | Version, declared engines and optional packages of `@testmuai/kane-cli` | `registry.npmjs.org` |
| `github-repo.json` | Stars, forks, open issues of `LambdaTest/kane-cli` | `api.github.com` |
| `setup-prompt.txt` | The prompt the product page's button copies | The product page |

npm download counts include mirrors, CI and bots. Read ratios as orders of magnitude.

Also read on 13 December, not saved as files:

- Product page hero: `npm install -g @testmuai/kane-cli` and `brew install LambdaTest/kane/kane-cli`. The setup command with `--ref` does not appear.
- "Start free" leads to a register form with Google, GitHub or "Work email". Sign-in links go to `accounts.lambdatest.com`.
- `https://www.testmuai.com/kane-cli/llms.txt`: "Kane CLI: 10,000 credits for 7 days" and "no free-forever plan".
- `https://www.testmuai.com/kane-cli-agent/AGENTS.md`: 21,390 bytes; says commands were last checked against kane-cli 0.10.6.
