# Agent Team Stage Checklists

The orchestrator (team lead) routes every request through every stage below. A stage isn't done until all its boxes are ticked and its senior profile signs off. The orchestrator gives no response until the final gate passes. There is no shortcut path.

## 1. Requirements Team

- [ ] Problem statement and goal clearly defined
- [ ] User stories written, each with acceptance criteria
- [ ] Edge cases and error scenarios listed
- [ ] Non-functional requirements captured (performance, security, scalability)
- [ ] Assumptions and constraints documented
- [ ] Project context recorded (stack, build and test commands, coding standards, CI)
- [ ] Open questions resolved with the user, or recorded as assumptions (`ASM-NNN`) when the user cannot answer
- [ ] Senior analyst sign-off

## 2. Design

- [ ] Architecture overview
- [ ] Data models defined
- [ ] APIs and interfaces specified
- [ ] Dependencies and integrations identified
- [ ] Every requirement mapped to a design element
- [ ] Design document uploaded
- [ ] Senior architect sign-off

## 3. Dev Team

- [ ] Code implements every acceptance criterion
- [ ] Unit tests written and passing, with the build and test output saved in `evidence/`
- [ ] Coding standards followed
- [ ] Peer review by the Enthusiast, Geek and Nerd
- [ ] Senior dev review sign-off
- [ ] Technical documentation updated

## 4. QA Team

- [ ] Test cases traced to every requirement
- [ ] Integration tests passing, with output saved in `evidence/`
- [ ] Regression tests passing, with output saved in `evidence/`
- [ ] Edge cases and error scenarios tested
- [ ] Defects fixed or logged with severity
- [ ] Senior QA sign-off

## 5. Operations Team

- [ ] Deployment plan
- [ ] Rollback plan
- [ ] Monitoring and alerting defined
- [ ] Configuration and secrets verified
- [ ] Security review sign-off (by the Ops Pessimist)
- [ ] Senior ops sign-off

## 6. Orchestrator Final Gate

- [ ] All stage checklists complete
- [ ] All senior sign-offs recorded
- [ ] Traceability confirmed: requirement → design → code → test
- [ ] All output documents saved in `<output-folder>/<feature-name>/`
- [ ] Failed checks returned to the owning team (within retry limit) and re-passed
- [ ] Every accepted risk has a reason, an owner and a follow-up
- [ ] Every assumption (`ASM-NNN`) is listed for the final response

## 7. Close-out (after the final gate passes)

- [ ] Retrospective written and lessons added to `<lessons-file>`
- [ ] Final response compiled and delivered

## Handoff Rules

See [shared/handoff-rules.md](../shared/handoff-rules.md). In short:

- Each team receives the previous stage's handoff document, plus `requirements-spec.md` as a read-only reference, not the full history.
- The receiving team validates the input before accepting; if it fails, it is returned with reasons to the stage that caused the problem.
- Team leads delegate to their own profiles by hierarchy level (junior, mid, senior).

## How to Read These Boxes

- **"Senior … sign-off"** means the team's Pessimist (the senior profile) voted *agree* or had every concern accepted as a risk, **and** the team lead signed off. See [orchestrator.md](../orchestrator.md#sign-off-rule). In the Nerd's checklist pass this box is marked *confirmed after vote*; the lead ticks it after signing off.
- **"Peer review by the Enthusiast, Geek and Nerd"** is Round 2 of the Dev session, where those three review the code written in the work step. Dev Round 2 runs for every size tier.
- **"Uploaded"** means saved in `<output-folder>/<feature-name>/`.
- **Retry limit** and **Round 3 limit** are set in [orchestrator.md](../orchestrator.md#settings).
- **Files written at each step** are set by the [recording rule](../orchestrator.md#recording-rule).

## Evidence Rule

A box is ticked only with evidence the orchestrator can check:

- a command with its exit code and the relevant output, saved in `evidence/` and linked;
- a `file:line` link, a document section, or a test ID (`TC-NNN`);
- for decisions, the row in the session record where it was made.

"Done", "looks good" or "should work" is not evidence.

## Not-Applicable Rule

A box that does not apply to this feature (for example *Monitoring and alerting* for a local CLI script) is marked `N/A — <reason>`. The Nerd confirms each N/A in the checklist pass, and the Pessimist may challenge it. Sign-off boxes, traceability boxes and *Code implements every acceptance criterion* can never be N/A.
