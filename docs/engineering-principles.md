# Engineering Principles

## 1. Purpose and Applicability

This document supplements [Common Engineering Principles](common-engineering-principles.md) with ProjectWorkspace-specific constraints. The [architecture](architecture.md) describes the current implementation, and [Project Instructions](project-instructions.md) defines execution boundaries and project requirements. Shared standards are adopted without modification.

## 2. Workspace Architecture

- Preserve the modular Bash implementation and the shared workspace preparation workflow used by the graphical launcher and command-line entry point.
- Keep project-specific workspace settings in JSON configuration rather than embedding individual project settings in application scripts.
- Preserve repository-relative configuration and library path resolution so entry points remain usable through symbolic links and from different working directories.
- Use the existing KDE Plasma and desktop application integration interfaces for workspace preparation. Changes to these interfaces or architectural responsibilities require separate approval.

## 3. Configuration Boundary

- Maintain the committed `config/projects.example.json` template separately from the Git-ignored local `config/projects.json`.
- Treat local configuration as trusted user input, including the configured editor command. Do not include private project URLs, user-specific paths or credentials in shared configuration examples.

## 4. Graphical Integration and Validation

- Distinguish isolated Bash and configuration checks from live graphical desktop integration. A successful process launch does not establish that an application window opened or appeared on the intended virtual desktop.
- Live desktop integration testing takes place on the Fedora Linux host under owner control. The planned Docker Sandbox must not receive access to the host graphical desktop session.
- Document existing implementation limitations as observations; do not treat them as approved remediation requirements.
