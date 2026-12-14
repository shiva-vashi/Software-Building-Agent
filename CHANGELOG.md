# Changelog

All notable changes to this project are recorded in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- README: a *Self-learning feedback loop* section, with a diagram, that explains how each run reads the lessons file at preflight, runs a retrospective and records new lessons for the next feature.
- `.github/pull_request_template.md` with *What and why* and *How it was tested* sections.
- Branch flow: feature branches merge into `stage`, and only `stage` merges into `main`. The Enforce Branch Rule workflow (shared, `shiva-vashi/shared-workflows@v1`) fails any other pull request into `main`.
- Create Pull Request workflow (shared, `@v1`): opens a pull request with its description filled from the template and the branch's new CHANGELOG entries.
- Create Release workflow: tags `main` as `v<version>` and publishes a GitHub release with that version's CHANGELOG section as its notes. It stops if the tag exists or the section is missing.
- README: a *Contributing and releases* section with the branch flow, the workflows and the release steps.

### Changed

- README: the feedback loop diagram is now three color-coded rows (Read, Build and reflect, Record) of three steps each, so it reads clearly at normal page width.
- `agent-team/config.local.template.json` now sets every key to `null`. A `config.local.json` copied from it keeps every value from `config.json` until you set one, so later changes to the defaults still apply. Before, the template held the same values as `config.json`, and a copy fixed them in place.
- README: the Configuration section explains the `null` template, names the default output paths and describes `models.default`.
