# Software-Building-Agent

A custom AI agent for GitHub Copilot (VS Code / Visual Studio) and Claude Code that builds software features through five agent teams: **Requirements → Design → Dev → QA → Ops**. Each team runs a recorded discussion between four profiles (Pessimist, Nerd, Enthusiast, Geek), ticks its stage checklist and signs off before handing off. The orchestrator gives no final response until every team signs off and the final gate passes. After each feature, it runs a retrospective and records lessons that the next feature starts from, so the agent improves with every run in your workspace.

## Quick start

```powershell
.\.github\agents\Install-Agent.ps1
```

### Where the agent is available after setup

The installer copies the agent to your user profile, so it works in **every** solution and workspace, not only this repository.

| Tool | Agent file | Resource files |
|---|---|---|
| Visual Studio (Copilot) | `%USERPROFILE%\.copilot\agents\software-building-orchestrator.agent.md` | `%USERPROFILE%\.copilot\agents\SoftwareBuildingAgent\agent-team\` |
| GitHub Copilot Chat | `%USERPROFILE%\.github\agents\software-building-orchestrator.agent.md` | `%USERPROFILE%\.github\agents\SoftwareBuildingAgent\agent-team\` |
| Claude Code | `%USERPROFILE%\.claude\agents\software-building-orchestrator.md` | `%USERPROFILE%\.claude\agents\SoftwareBuildingAgent\agent-team\` |

- Use `-Target Copilot` or `-Target Claude` to install for one tool only. `-Target Copilot` covers both Copilot rows.
- To pick up changes to `agent-team/`, run the installer again. To remove the agent, run it with `-Uninstall`.

> **Important: close and reopen your IDE.** Agents are only loaded at startup. After running the installer (including re-installs and uninstalls), **close every open Visual Studio / VS Code window**, then open them again. Until you do, the agent won't appear, or the old version keeps running.

- Where to find the agent after reopening:
  - **Visual Studio / VS Code:** pick `software-building-orchestrator` from the Copilot Chat agent list.
  - **Claude Code:** start a new session, then select it as an agent type, or ask to "use the software building orchestrator agent".

### First request

After closing and reopening Visual Studio / VS Code, select `software-building-orchestrator` and ask:

```text
Build feature "export-csv": let users export their order history as a CSV file.
```

Outputs are written to `<outputFolder>/<feature-name>/` in your workspace, where `outputFolder` comes from `agent-team/config.json`.

## Self-learning feedback loop

Every feature run feeds what went wrong into the next one, through a lessons file shared by all features in the workspace (`lessonsLearnedFile`, by default `.AgentOutput/lessons-learned.md`).

```mermaid
flowchart TB
    subgraph R1["① Read"]
        direction LR
        A([New feature request]) --> B[Preflight:<br/>read lessons file] --> C[Pass lessons<br/>to each team lead]
    end
    subgraph R2["② Build and reflect"]
        direction LR
        D[Teams run:<br/>Requirements → Design →<br/>Dev → QA → Ops] --> E{Final gate<br/>passed?}
        E -- No --> D
        E -- Yes --> F[Retrospective:<br/>retries, returns,<br/>escalations, unclear rules]
    end
    subgraph R3["③ Record"]
        direction LR
        G[Add new lessons<br/>with feature and date] --> H[Merge duplicates,<br/>drop stale lessons] --> I[(Lessons file<br/>↺ read by the<br/>next feature)]
    end
    R1 --> R2 --> R3

    classDef read fill:#dbeafe,stroke:#2563eb,color:#1e3a8a
    classDef build fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef record fill:#dcfce7,stroke:#16a34a,color:#14532d
    class A,B,C read
    class D,E,F build
    class G,H,I record
```

1. **Read.** At preflight, the orchestrator reads the lessons file and hands each team lead the lessons that apply to its stage. Each profile's prompt lists them under *Lessons that apply*.
2. **Reflect.** After the final gate passes, the orchestrator fills `retrospective.md` in the feature folder. It records retries and their causes, upstream returns, escalations, assumptions, and checklist items or rules that were unclear.
3. **Record.** It adds each lesson that applies to future features to the lessons file, one line each, with the feature name and date. It merges duplicates and deletes lessons that no longer apply, so the file stays short.

The lessons file is plain Markdown. You can read, edit or delete lessons yourself. Nothing is sent to or learned by the underlying model; the learning lives only in this file.

## Configuration

Defaults live in `agent-team/config.json`. To override them, copy `agent-team/config.local.template.json` to `agent-team/config.local.json` (in the installed copy, or in the repo before installing) and replace `null` with a value for each key you want to change. Every key starts as `null`, which keeps the value from `config.json`, so later changes to the defaults still reach you. The file is git-ignored and kept by the installer on reinstall.

For example, to move the outputs from the default `.AgentOutput` folder and give QA its own model:

```json
{
  "outputFolder": "agent-runs",
  "lessonsLearnedFile": "agent-runs/lessons-learned.md",
  "models": {
    "teams": { "qa": "claude-opus-5.5" }
  }
}
```

- `outputFolder`, `lessonsLearnedFile`: relative to the workspace root, or absolute. Defaults: `.AgentOutput` and `.AgentOutput/lessons-learned.md`. Changing one does not change the other; set both to move both.
- `models.default`: model for every subagent whose persona and team have none.
- `models.personas.<persona>` (`enthusiast`, `geek`, `nerd`, `pessimist`): model for that persona in every team. Used first, then `models.teams.<team>`, then `models.default`, then the host's model. A model the host can't select is skipped.
- `models.teams.<team>` (`requirements`, `design`, `dev`, `qa`, `ops`): model for that team's subagents when the persona has none. Use model names your host supports. See `agent-team/config.json` for the current choices.

## Contributing and releases

Changes go from a feature branch into `stage`, and only `stage` merges into `main`. Each pull request adds its entries under `## [Unreleased]` in `CHANGELOG.md`.

| Workflow | What it does |
|---|---|
| Enforce Branch Rule (shared) | Fails a pull request into `main` that doesn't come from `stage`. Check name: `branch-rule / Source must be stage` |
| Create Pull Request (shared) | **Actions › Create Pull Request** opens a pull request whose description is filled from `.github/pull_request_template.md` and the branch's new `CHANGELOG.md` entries |
| Create Release | **Actions › Create Release** tags `main` as `v<version>` and publishes a GitHub release with that version's `CHANGELOG.md` section as its notes |

The shared workflows come from [shiva-vashi/shared-workflows](https://github.com/shiva-vashi/shared-workflows), pinned at `@v1`.

To release:

1. In the pull request from `stage` into `main`, rename `## [Unreleased]` in `CHANGELOG.md` to `## [<version>] - <date>`, for example `## [1.0.0] - 2026-12-14`, and add a new empty `## [Unreleased]` above it.
2. Merge it, then run **Actions › Create Release** with the version, for example `1.0.0`. A version with a suffix such as `1.1.0-rc.1` is published as a pre-release.

The code of conduct, contributing guide, security policy and issue templates come from the organization's [.github](https://github.com/shiva-vashi/.github) repository.

## License

This project is licensed under the [MIT License](LICENSE).
