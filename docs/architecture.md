# Architecture

## 1. Overview

ProjectWorkspace (PW) is a lightweight, configuration-driven Bash application that prepares a project-specific development workspace in KDE Plasma 6. It creates or selects a virtual desktop, opens a Visual Studio Code workspace, prepares a Konsole terminal and opens project-related web resources in Google Chrome.

The application is intended to run within the user's Linux graphical desktop session. It coordinates installed desktop applications rather than implementing an editor, terminal, browser or desktop manager of its own.

This document describes the implementation currently present in the repository. Installation and usage are documented in the [README](../README.md). Engineering standards and agent workflows are maintained separately.

## 2. Architectural Approach

The application uses a modular Bash architecture with JSON-based configuration. Two executable entry points provide graphical and command-line access to the same workspace preparation workflow. Sourced Bash modules encapsulate configuration, shared utilities and interactions with desktop applications.

Project-specific values are externalized into a local configuration file. This allows additional projects to be configured without modifying the application logic. The implementation relies on existing Linux and KDE capabilities, minimizing additional application infrastructure and dependencies.

## 3. Component Architecture

```mermaid
flowchart TD
    User[User] --> Launcher[Graphical launcher]
    User --> CLI[Command-line entry point]
    Launcher -->|Selected project name| CLI
    Launcher -->|Reads project names| ConfigFile[(config/projects.json)]
    CLI --> Config[configuration.sh]
    Config -->|Loads and validates| ConfigFile
    Config -->|Parses JSON| JQ[jq]
    CLI --> Desktop[desktop.sh]
    CLI --> Editor[editor.sh]
    CLI --> Terminal[terminal.sh]
    CLI --> Browser[browser.sh]
    CLI --> Common[common.sh]
    Desktop -->|busctl / D-Bus| KWin[KWin virtual desktops]
    Editor -->|Editor command| VSCode[Visual Studio Code]
    Terminal -->|konsole / qdbus| Konsole[Konsole]
    Browser -->|google-chrome| Chrome[Google Chrome]
    Launcher --> Dialog[kdialog]
```

The command-line entry point sources the six library modules into a single Bash process. The application modules use configuration accessors and shared utility functions; they are not independent services or subprocesses.

### 3.1 Component Responsibilities

| Component | Responsibility |
|---|---|
| `bin/project_workspace_launcher` | Checks launcher prerequisites and configuration availability, presents project names through `kdialog`, and invokes the command-line entry point with the selected name. |
| `bin/project_workspace` | Resolves the repository path, sources library modules and orchestrates workspace preparation in a fixed sequence. |
| `lib/configuration.sh` | Loads the selected project through `jq`, stores its JSON representation in `PROJECT_JSON`, validates required values and exposes configuration accessors. |
| `lib/common.sh` | Provides informational and error logging, command and filesystem existence checks, and a shared command-execution helper. |
| `lib/desktop.sh` | Queries KWin virtual desktops, creates a desktop when lookup returns no match, switches to the target desktop and waits for the current desktop to match the requested ID. |
| `lib/editor.sh` | Attempts to detect an existing VS Code process associated with the workspace; otherwise starts the configured editor in a new window. |
| `lib/terminal.sh` | Reuses or creates a Konsole tab when the required session context is available; otherwise starts a separate Konsole window. |
| `lib/browser.sh` | Extracts configured URLs and submits them to Google Chrome in a new window. |

## 4. Execution Flow

```mermaid
sequenceDiagram
    actor User
    participant Launcher as project_workspace_launcher
    participant Main as project_workspace
    participant Config as configuration.sh
    participant Desktop as desktop.sh
    participant Editor as editor.sh
    participant Terminal as terminal.sh
    participant Browser as browser.sh

    alt Graphical project selection
        User->>Launcher: Start launcher
        Launcher->>Launcher: Validate prerequisites and list projects
        Launcher-->>User: Display project selector
        User->>Launcher: Select project
        Launcher->>Main: Pass project name
    else Direct invocation
        User->>Main: Pass project name
    end
    Main->>Config: Load and validate selected project
    Config-->>Main: Project configuration
    Main->>Desktop: Prepare virtual desktop
    Desktop->>Desktop: Find or create desktop, switch and wait
    Desktop-->>Main: Desktop ready
    Main->>Editor: Launch or detect editor
    Main->>Terminal: Select/create tab or launch window
    Main->>Browser: Launch Chrome with configured URLs
```

The sequence describes successful orchestration, not confirmation that all graphical applications have successfully opened. Cancelling graphical project selection exits without invoking the main entry point; failed synchronous validation stops the affected workflow.

### 4.1 Entry Points and Path Resolution

Both entry points resolve their own script paths using `readlink -f` and derive the repository root from the `bin/` directory. Configuration and library paths are therefore resolved relative to the repository rather than the caller's working directory. This supports invocation through symbolic links.

The graphical launcher validates JSON syntax and obtains the configured project names. The command-line entry point performs the selected project's required-value and prerequisite checks before desktop preparation.

### 4.2 Desktop Preparation

`desktop.sh` communicates with the KWin D-Bus service through `busctl --user`:

- Service: `org.kde.KWin`
- Object: `/VirtualDesktopManager`
- Interface: `org.kde.KWin.VirtualDesktopManager`

The module looks up the desktop by its configured name using the `desktops` property. When lookup returns no match, it reads the `count` property and calls `createDesktop`. It sets the `current` property to the target desktop ID and polls it up to 20 times, with a 0.1-second sleep after each unsuccessful check.

Before switching, it records whether the target desktop differs from the current desktop in `VIRTUAL_DESKTOP_CHANGED`. The terminal module uses this state when choosing between tab management and window creation.

The desktop is prepared before application launch to establish the intended graphical context. The implementation does not explicitly move or verify application windows on the target desktop after launch.

### 4.3 Application Management

| Application | Current behavior |
|---|---|
| VS Code | Checks process command lines matching `^/usr/share/code/code` for the configured workspace path. If no match is found, launches the configured editor with `--new-window`. |
| Konsole | If the desktop did not change, `KONSOLE_DBUS_SERVICE` and `KONSOLE_DBUS_WINDOW` are both set, and `qdbus` is available, searches sessions by configured title. Selects a matching session or creates a new one through D-Bus. Otherwise starts a separate Konsole instance using the configured working directory and title. |
| Chrome | Collects URL strings in their configured order and starts `google-chrome --new-window` with those values as arguments. |

New editor, Konsole window and Chrome processes are launched asynchronously with standard output and standard error redirected to `/dev/null`. D-Bus-based Konsole tab operations are synchronous.

## 5. Configuration Architecture

Project configuration is stored in `config/projects.json`, which is excluded from source control. The committed `config/projects.example.json` provides the configuration template. The root JSON object contains a `projects` array; each entry represents one project environment.

| Property | Architectural use |
|---|---|
| `name` | Identifies the project and supplies its graphical selector label. |
| `directory` | Supplies the project working directory for terminal creation. |
| `workspace` | Identifies the VS Code workspace file. |
| `virtualDesktop` | Identifies the target KDE virtual desktop by name. |
| `terminalTitle` | Supplies the Konsole title used for session matching and creation. |
| `editor.command` | Specifies the editor executable. |
| `browser.urls[].name` | Describes the resource in configuration; not consumed by browser launch logic. |
| `browser.urls[].url` | Supplies a resource URL to Chrome. |

The selected project is stored as JSON in the main Bash process. Modules retrieve values through functions in `configuration.sh`. The current validator requires nonempty, non-null required values, an existing project directory and workspace file, an available editor command and a nonempty aggregate URL value. It does not enforce a complete JSON schema, project-name uniqueness or individual URL validity.

## 6. Runtime Boundaries and Dependencies

| Dependency | Role |
|---|---|
| Linux and KDE Plasma 6 | Host operating system and graphical desktop environment. |
| Bash and standard Linux utilities | Entrypoints, orchestration, path resolution, process detection and parsing. |
| `jq` | JSON parsing and configuration retrieval. |
| `kdialog` | Graphical project selection and launcher error dialogs. |
| `busctl` | KWin virtual desktop operations on the user D-Bus session. |
| `qdbus` | Konsole session lookup, creation and selection when session context is available. |
| Visual Studio Code, Konsole and Google Chrome | External desktop applications coordinated by PW. |

PW executes with the invoking user's permissions and depends on the desktop session and locally installed tools. No application server, database or persistent PW background service is implemented. Application authentication, browser sessions and remote resource access remain the responsibility of the launched applications and the user. The application reads local project configuration and passes values to external commands; configuration is accordingly trusted local input, including the selected editor executable. No credential storage or authentication integration is implemented by PW.

## 7. Current Limitations

- Application process startup is asynchronous; the entry point can return success even when a background application fails to start. Application window placement is not verified.
- Dependency checks are performed at different stages, and the browser dependency validation function is not invoked by current orchestration.
- Desktop lookup does not distinguish all D-Bus lookup failures from an absent desktop, and desktop name parsing depends on the textual `busctl` representation.
- VS Code reuse depends on a hardcoded process executable path and workspace command-line matching. Konsole reuse depends on inherited D-Bus session context and desktop-change state. Browser reuse is not implemented; Chrome is requested to open a new window per launch.
- Configuration validation does not fully enforce types, uniqueness or URL validity.

These are observations of the existing implementation, not approved changes or new architectural requirements. Live graphical integration has not been verified in the review environment; the behavior depends on the installed desktop applications and user session. Remediation and additional validation belong to separately approved work.
