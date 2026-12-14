# Run State: <feature-name>

The orchestrator updates this file after every stage, return and escalation. A new session resumes from it.

- **Request:** <user request, verbatim>
- **Size tier:** S / M / L, because <reason>
- **Config:** output folder `<path>`, lessons file `<path>`, models per team (requirements, design, dev, qa, ops) and per persona (enthusiast, geek, nerd, pessimist) as resolved from `config.json` + `config.local.json`
- **Current stage:** Requirements / Design / Dev / QA / Ops / Final gate / Done
- **Status:** in progress / waiting for user / blocked / done
- **Waiting on:** none / <question or decision>

| Stage | Status | Latest session | Retries | Upstream returns received |
|---|---|---|---|---|
| Requirements | not started | | 0 | 0 |
| Design | not started | | 0 | 0 |
| Dev | not started | | 0 | 0 |
| QA | not started | | 0 | 0 |
| Ops | not started | | 0 | 0 |

## Log

| Date | Event |
|---|---|
