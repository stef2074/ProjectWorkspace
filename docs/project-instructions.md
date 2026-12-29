# Project Instructions

## 1. Project Overview

ProjectWorkspace (PW) prepares a project-specific development workspace in KDE Plasma 6 using modular Bash scripts and JSON configuration. See `docs/architecture.md` for the current implementation and `README.md` for prerequisites, installation and usage.

## 2. Authoritative Documents

| Document | Responsibility |
|---|---|
| `AGENTS.md` | Agent responsibilities, workflow, authorization and approval checkpoints. |
| `docs/common-engineering-principles.md` | Shared engineering standards, adopted without modification. |
| `docs/engineering-principles.md` | PW-specific engineering constraints; supplements the common standards. |
| `docs/architecture.md` | Current architecture, dependencies, behavior and limitations. |
| `README.md` | User-facing setup, configuration and usage. |
| Jira project PW | Approved task requirements and acceptance criteria. |

Follow the source precedence and workflow in AGENTS.md. Preserve existing architectural decisions, functionality and historical records. Do not introduce unapproved requirements, dependencies or refactoring.

## 3. Project Configuration

| Setting | Value |
|---|---|
| Project | ProjectWorkspace (PW) |
| Repository | https://github.com/stef2074/ProjectWorkspace |
| Host workspace | `~/Code/ProjectWorkspace` |
| Technology | Bash, JSON, jq and D-Bus |
| Runtime environment | Fedora Linux with KDE Plasma 6 |
| Planning agent | ChatGPT |
| Implementation agent | Codex |
| Docker Sandbox | `pw` (planned; not configured) |
| Work tracker | Jira, project key PW |

## 4. Development and Execution Boundaries

- Use the PW Docker Sandbox for Codex-assisted repository analysis, approved implementation and isolated validation once sandbox readiness has been verified.
- Perform live integration testing of KDE Plasma, KWin, D-Bus, Konsole, Visual Studio Code and Google Chrome on the Fedora Linux host under owner control.
- Do not grant the sandbox access to the host graphical desktop session.
- The owner retains control of state-changing Git operations and restricted external operations as specified in AGENTS.md.
- Verify the repository, branch, working tree, applicable instructions and effective tool permissions before execution.

## 5. Configuration and Security

- Preserve the distinction between the committed `config/projects.example.json` template and local, Git-ignored `config/projects.json`.
- Treat the local project configuration according to the trust boundary documented in the architecture. Do not expose local paths, private URLs or credentials in shared examples, reports or prompts.
- Do not add credentials to the repository or grant unapproved filesystem, network or integration access.
- Sandbox network policies, credential handling, authentication and integration permissions must be verified and approved before dependent work. This document does not authorize installation, policy changes or access expansion.

## 6. Validation

Select validation appropriate to the approved task. Isolated checks may include Bash syntax, JSON parsing, configuration validation, CLI behavior, and controlled tests of external command interfaces. These are proposed validation categories, not an established test suite.

Live desktop behavior requires host testing. Verify applicable workspace selection, desktop switching, editor and terminal behavior, browser launch, error conditions and regression behavior against approved acceptance criteria. Distinguish observed outcomes from expected behavior and disclose checks that cannot be performed.

Exact validation commands, tools and prerequisites remain to be verified. Do not introduce a mandatory new testing framework without approval.

## 7. Documentation and Work Tracking

Use the documentation organization and Git authorization boundaries established in AGENTS.md. Keep Jira requirements and acceptance criteria authoritative; reference repository documentation and evidence instead of duplicating them.

Before closing a task, obtain owner acceptance and verify applicable validation, documentation and Git outcomes. The existing architecture limitations are observations, not approved implementation changes.

## 8. Setup Readiness

The project configuration and execution boundaries are approved. The following remain pending:

- Verify the repository state, default branch, Git remote and project document locations.
- Complete and approve Git and Jira workflow conventions.
- Configure the Docker Sandbox and verify Codex access, isolation, tooling and resource limits.
- Verify Jira and GitHub integration readiness and authorized operations.
- Confirm applicable Bash-specific standards and validation commands.
- Confirm owner acceptance and repository placement of the reconciled documentation.

Do not treat the pending items as verified or as authorization to perform restricted operations.
