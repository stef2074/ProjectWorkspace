# Common Engineering Principles

## 1. Purpose and Applicability

These standards apply to custom software, scripts, infrastructure, configuration, automation and tests across projects. Apply separate language and technology standards only where relevant. Prefer understandable, secure, reliable and maintainable solutions over cleverness or speculative complexity.

This document defines engineering practices, not project architecture or authorization. `AGENTS.md` governs agent execution, workflow and approval boundaries; `docs/project-instructions.md` defines project requirements; `docs/architecture.md` records project-specific design decisions. Resolve conflicts with the project owner before proceeding. Adoption does not authorize retroactive refactoring or changes to existing approved contracts.

## 2. Core Engineering Principles

- **Readability:** Use descriptive names, small cohesive functions, explicit control flow and meaningful interfaces. Avoid deep nesting, clever one-liners and hidden side effects.
- **Single responsibility:** Separate business logic, configuration, validation, orchestration, infrastructure and presentation where warranted. Keep domain logic independent of infrastructure implementations.
- **Explicit dependencies:** Prefer parameters, constructor injection or appropriate framework injection over global mutable state and service locators. Use abstractions at meaningful boundaries; do not create interfaces or layers without a justified purpose.
- **Reuse:** Centralize proven common behavior without creating speculative frameworks or placeholder components.
- **Simplicity:** Implement current requirements incrementally. Prefer standard libraries and established platform capabilities when sufficient.
- **Compatibility:** Preserve existing functionality, interfaces, data formats and protective controls. Assess migration and regression risks before changing contracts.
- **Automation:** Favor repeatable, scripted operations over repetitive manual administration. Make execution deterministic where practical.
- **Testability:** Separate deterministic logic from environmental side effects and provide controlled, substitutable external interfaces.
- **Maintainability:** Use supported technologies and established extension mechanisms. Avoid direct modifications to vendor-managed code.

## 3. Naming, Formatting and Code Documentation

Use meaningful names that communicate responsibility or intent. Name functions and methods for their actions. Avoid vague names such as `Helper`, `Misc` or `data` when a more precise name is available. Follow applicable language and project conventions consistently.

Preserve purposeful alignment, indentation, import organization and whitespace. Do not apply unrelated formatting or automated fixes that conflict with approved conventions.

### 3.1 Mandatory Code Documentation

Document all custom code and automation using appropriate language conventions. Documentation must be concise, accurate and useful for maintenance, troubleshooting and extension.

| Scope | Document as applicable |
|---|---|
| Script or module | Purpose, responsibilities, usage, prerequisites, inputs, outputs, side effects, limitations and security boundaries. |
| Class | Responsibility, interfaces, invariants and lifecycle. |
| Function or method | Purpose, parameters, return values, exceptions, assumptions and side effects. |
| Complex logic | Algorithm, parsing, transformations, boundary conditions and design rationale. |
| Security control | Risk addressed, trust boundary, protective behavior and limitations. |
| Error handling | Recovery, retry, fallback, cleanup and failure-reporting rationale. |
| Configuration | Purpose, accepted values, dependencies, defaults and constraints. |
| Tests | Behavior under test and rationale for non-obvious fixtures or assertions. |

Comments explain why a decision or non-obvious operation is necessary. Interface documentation explains the contract. Use both where appropriate. Prefer clearer code over comments that compensate for unnecessarily complex implementation. Avoid restating obvious statements, empty documentation sections, arbitrary comment-density targets and duplicate explanations.

Keep documentation synchronized with behavior. Correct in-scope deficiencies and report unrelated issues without expanding scope. Never include secrets or sensitive production information in comments or examples.

## 4. Configuration and Dependencies

- Separate environment-specific settings from implementation. Keep approved non-secret examples and templates in source control; protect local sensitive configuration.
- Define one authoritative source for defaults and deterministic configuration precedence. Document required settings, types, permitted values and cross-field constraints.
- Validate configuration and external inputs before dependent operations. Reject ambiguous, duplicate, unsupported or unknown settings where the schema requires strict validation. Do not confuse parsing or type annotations with runtime validation.
- Use explicit encodings and safe parsers. Bound input size and processing according to risk. Treat configuration as data, not executable instructions.
- Do not silently rewrite user configuration, weaken safety controls or grant restricted authorization through configuration.
- Keep effective configuration stable during an operation; record sanitized provenance or version information when needed for reproducibility.
- Evaluate direct and transitive dependencies for compatibility, support, maintenance, security and licensing. Obtain approval for material dependency and tooling changes.
- Use trusted distribution sources, documented version constraints and reproducible isolated environments. Exclude local environments, caches and generated build artifacts from source control unless explicitly required.

## 5. Security and Environment Management

- Apply least privilege, MFA where supported, defense in depth, safe defaults and explicit trust boundaries. Verify effective permissions and restrictions; instructions and tool settings alone are not security boundaries.
- Keep secrets in approved credential storage. Prefer short-lived credentials, managed identities or workload federation where supported. Never expose secrets through code, configuration examples, logs, prompts, reports, command output or source control.
- Separate development, testing, staging and production as appropriate. Use synthetic or approved sanitized data. Prevent non-production systems from triggering live payments, customer communications, production webhooks or unauthorized production changes.
- Validate untrusted inputs, paths and external responses. Prevent unsafe deserialization, command injection, unauthorized traversal, unsafe link handling, accidental overwrite and unbounded resource consumption as applicable.
- Minimize sensitive data collection and retention. Sanitize diagnostics before persistence or publication; protect private evidence and output permissions. Sanitization is not a guarantee that arbitrary secrets will be detected.
- Restrict filesystem, network and integration access to approved resources. Preserve TLS verification. Do not bypass controls or automatically escalate privileges or switch execution environments.
- Verify prerequisites, target identity, permissions and relevant initial state before active operations. Revalidate at sensitive operation boundaries. Fail safely when authorization, ownership or safety is uncertain.
- Preserve existing resources and unrelated workloads. Verify backups and recovery procedures before significant changes. Distinguish vulnerabilities, potential exposure, suspicious activity, confirmed compromise and verified remediation.
- Obtain explicit authorization for restricted operations in accordance with `AGENTS.md`. A plan, configuration setting or execution mode is not deployment or destructive-operation authorization.

## 6. Reliable Execution and Error Handling

Centralize orchestration, shared diagnostics and external execution where justified. Use structured process arguments rather than shell interpretation where practical. Bound execution time, captured output and resource consumption.

Handle expected failures at a boundary capable of meaningful recovery. Do not swallow exceptions or substitute success after failure. Retry only transient failures when safe, bounded and justified; avoid duplicate terminal error logging. Verify actual state after uncertain external operation outcomes before further modifications.

Continue independent work after recoverable failures only when safe. Skip operations with unmet dependencies and explain why. Safety takes precedence over completeness.

For temporary resources, track ownership, preserve initial state, prevent conflicting operations where necessary and clean up verified owned resources in reverse dependency order. Attempt cleanup after recoverable failures and interruptions. Report incomplete cleanup and verify final state. Recovery of resources from previous runs requires appropriate separate authorization.

Document input/output contracts, failure categories, partial-result behavior and exit statuses where applicable. Keep machine-readable output separate from diagnostics when required by the interface. Preserve established contracts unless a change is approved.

## 7. Logging, Reporting and Evidence

Use the established logging framework and consistent severity levels. Include operation, outcome, duration, safe correlation identifiers, retry counts and error categories where useful. Provide actionable, sanitized diagnostics rather than raw sensitive input or exception text.

For structured validation or reporting systems:

- Separate expectations, observations and conclusions. Missing evidence cannot establish success.
- Use stable identifiers and traceability to requirements where needed. Distinguish failed, skipped, unsupported and unverified behavior.
- Separate execution completion from acceptance or readiness. Base readiness on applicable mandatory criteria, including cleanup and preservation, rather than pass percentages alone.
- Generate multiple output formats from the same finalized result when applicable. Keep output deterministic and document schema and status contracts.
- Use UTC timestamps and monotonic elapsed durations where relevant. Bound evidence collection and protect report files from unauthorized access and accidental overwrite.
- Preserve useful partial results when safe; report reporting failures explicitly.

## 8. Testing, Review and Acceptance

Define acceptance criteria and identify risks before implementation. Select validation proportional to the change. Use independent, repeatable tests and synthetic fixtures; isolate real external integration tests and obtain applicable authorization.

| Category | Focus |
|---|---|
| Unit | Deterministic business logic, parsing, validation, calculations and classification. |
| Functional | Public interfaces, CLI arguments, outputs, exit statuses and expected behavior. |
| Integration | Component boundaries, storage, external adapters and approved dependencies. |
| Security and negative | Unauthorized operations, malformed inputs, resource limits, sensitive output and protective controls. |
| Failure and recovery | Timeouts, interruptions, retries, partial failures, cleanup and rollback. |
| Regression | Existing functionality, interfaces, output schemas and safeguards. |

Use test doubles where appropriate. Compare representative unchanged inputs against a verified baseline during restructuring. Choose persistent automated tests or transient validation according to approved project requirements; neither approach removes the obligation to validate applicable behavior.

Record actual results, environment, relevant commands, failures, skipped checks and limitations. Do not claim success from command execution alone or infer production readiness from isolated tests. Verify documentation and meaningful changes before acceptance. Delegate routine checks and consolidate related validation rather than repeatedly reviewing every minor detail.

## 9. Infrastructure and Deployment

Use reproducible infrastructure configuration and automation where justified. Keep desired state separate from environment values and credentials. Make infrastructure dependencies explicit.

Validate and review proposed changes before deployment. Verify target environment, identity, permissions, state/backend where applicable, replacements, deletions, disruption, cost, security and recovery implications. Obtain explicit deployment authorization separately from plan approval.

Validate new infrastructure patterns with a representative resource before broad adoption. Verify deployed state and applicable follow-up checks. Do not deploy infrastructure merely to validate documentation.

Prefer passwordless CI/CD authentication, narrowly scoped trust and deployment permissions. Separate authentication infrastructure from workloads when lifecycles differ. Protect deployment artifacts and state; preserve locking and avoid unauthorized state manipulation.

## 10. Source Control and Work Tracking

Use focused branches and logical commits with descriptive messages explaining the purpose of the change. When work tracking is used, associate branches, commits and pull requests with the applicable work-item identifier. Follow the approved project naming conventions and Git authorization boundaries in `AGENTS.md`.

Review status and diffs before approved commits. Exclude secrets, private evidence, customer data, backups, sensitive state, local environments and unnecessary generated artifacts. Use least-privilege repository and integration access.

Keep work-item requirements and acceptance criteria in the designated authoritative tracker. Record concise findings, decisions, approvals, validation and completion status; reference repository documents rather than duplicating them. Review changes and obtain applicable acceptance before merge, deployment or closure.

## 11. Documentation and Reporting Efficiency

**Document information once and reference it elsewhere.** Keep documentation proportional to complexity, risk and operational value.

| Document | Responsibility |
|---|---|
| `README.md` | Overview, prerequisites, setup and usage. |
| `AGENTS.md` | Agent workflow, execution boundaries and approvals. |
| `docs/project-instructions.md` | Project-specific requirements and constraints. |
| `common-engineering-principles.md` | Shared, language-independent engineering principles. |
| `docs/architecture.md` | Architecture, design decisions and rationale. |
| `docs/plans/` | Approved implementation scope, approach, risks and acceptance criteria. |
| `docs/reports/` | Actual changes, validation evidence, deviations, limitations and blockers. |
| `docs/tutorials/` | Reusable learning and operational procedures when justified. |

Maintain additional documentation only where required. Use architecture decision records when significant decisions warrant separate records; avoid duplicating architecture content.

- Keep plans concise and proportional to risk. A focused change description may suffice for approved low-risk documentation work where the workflow permits.
- Maintain cumulative implementation reports by meaningful increment when appropriate. Preserve approved historical evidence; review new material and affected earlier decisions rather than repeatedly rereading the entire report.
- Keep reports and conversational summaries concise. Record changes, actual validation results, deviations, blockers and outstanding decisions. Reference detailed evidence rather than reproducing it.
- Update affected documentation as implementation evolves. Distinguish planned configuration from verified behavior and reconcile discrepancies before acceptance.
- Create tutorials only for meaningful learning, significant new patterns or repeatable operational procedures. Include objective, prerequisites, relevant concepts, verified steps, validation, troubleshooting and limitations as applicable. Avoid redundant takeaway sections and duplicate implementation reports.
- Use official vendor documentation for technical behavior and command syntax. Request local evidence when needed to verify environment-specific facts. Keep examples sanitized and references relevant.
- Keep approved project documentation and agent context synchronized without duplicating entire standards in prompts or work-item comments.

## 12. AI-Assisted Functionality

Treat AI as an assistant, not an authoritative source of truth. Validate generated or extracted data with deterministic code before use. Use AI for drafts, structured extraction and explainable recommendations where appropriate. Do not allow irreversible decisions without applicable user authorization. Protect sensitive inputs and outputs.

## 13. Maintenance of These Standards

Maintain the shared master alongside the authoritative agent instructions. Keep project copies synchronized through approved updates. Project-specific exceptions, architecture and implementation details belong in project documentation, not the shared master. Propose changes to the shared standards for owner review before adoption; do not silently override approved project requirements.
