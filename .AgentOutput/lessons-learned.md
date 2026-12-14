# Lessons Learned

One line per lesson, with the feature name and date. Read at every preflight; keep it short.

- When a design widens access (read, write or network), design the matching safeguard in the same element. (consistency-check, 2026-12-09)
- When moving or renaming a path, search for the prose that describes it ("written as …"), not only the path string, and add that pattern to the check script. (consistency-check, 2026-12-09)
- Write session records step by step from the first step, so the user can follow the run. (consistency-check, 2026-12-09)
- In PowerShell, build Markdown text with single-quoted strings or the edit tool; backticks in double-quoted strings are escape characters and corrupt content. (consistency-check, 2026-12-09)
- After any change to `agent-team/` or `docs/`, rerun `.AgentOutput/consistency-check/evidence/consistency-check.ps1`. (consistency-check, 2026-12-09)
