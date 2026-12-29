# Project Workspace

Prepare your KDE Plasma 6 development workspace with a single command.

Project Workspace automates the repetitive steps involved in starting work on a project. It creates or switches to a KDE Plasma virtual desktop, launches Visual Studio Code, opens a Konsole terminal, and opens project-specific web resources in Google Chrome.

## Features

- Select a project from a graphical launcher
- Automatically create missing KDE Plasma virtual desktops
- Switch to the project's virtual desktop
- Launch a Visual Studio Code workspace
- Open a Konsole terminal with a custom title
- Open project-specific web resources in Google Chrome
- JSON-based project configuration
- Modular Bash implementation

## Requirements

- Linux
- KDE Plasma 6
- Bash
- `busctl`
- `qdbus`
- `jq`
- `kdialog`
- Visual Studio Code
- Konsole
- Google Chrome

## Installation

Clone the repository:

```bash
git clone https://github.com/stef2074/ProjectWorkspace.git
cd ProjectWorkspace
```

Create your local configuration:

```bash
cp config/projects.example.json config/projects.json
```

Make the launchers executable:

```bash
chmod +x bin/project_workspace
chmod +x bin/project_workspace_launcher
```

(Optional) Create symbolic links:

```bash
sudo ln -sf "$PWD/bin/project_workspace" /usr/local/bin/project_workspace
sudo ln -sf "$PWD/bin/project_workspace_launcher" /usr/local/bin/project_workspace_launcher
```

> [!NOTE]
> `config/projects.json` is intentionally excluded from version control so each developer can maintain their own project configuration.

## Usage

From the repository root, launch the graphical project selector or a project directly without creating symbolic links:

```bash
./bin/project_workspace_launcher
./bin/project_workspace ExampleProject
```

If you created the optional symbolic links (or added the `bin/` directory to your `PATH`), you can invoke the commands from any directory.

Launch the graphical project selector:

```bash
project_workspace_launcher
```

Or launch a project directly:

```bash
project_workspace <project-name>
```

Example:

```bash
project_workspace ExampleProject
```

## Configuration

Project Workspace is configured using `config/projects.json`.

The root JSON object contains a `projects` array. Each project entry defines:

| Property | Description |
|----------|-------------|
| `name` | Project name shown in the launcher. |
| `directory` | Project directory. |
| `workspace` | Visual Studio Code workspace file. |
| `virtualDesktop` | KDE Plasma virtual desktop name. |
| `terminalTitle` | Konsole window or tab title. |
| `editor.command` | Editor executable (for example `code`). |
| `browser.urls` | List of named URLs to open in Google Chrome. |

Example:

```json
{
  "projects": [
    {
      "name": "ExampleProject",
      "directory": "/home/your-user/Code/ExampleProject",
      "workspace": "/home/your-user/Code/ExampleProject/ExampleProject.code-workspace",
      "virtualDesktop": "DEV",
      "terminalTitle": "ExampleProject",
      "editor": {
        "command": "code"
      },
      "browser": {
        "urls": [
          {
            "name": "GitHub",
            "url": "https://github.com/your-user/ExampleProject"
          },
          {
            "name": "Issue Tracker",
            "url": "https://jira.example.com/projects/EXAMPLE"
          },
          {
            "name": "Documentation",
            "url": "https://docs.example.com"
          }
        ]
      }
    }
  ]
}
```

Each entry in `browser.urls` consists of:

- `name` — A descriptive label for the resource.
- `url` — The URL to open.

Configure one or more URLs for a project. URLs are opened in the order they appear in the configuration.

## Project Structure

```text
ProjectWorkspace/
├── bin/
│   ├── project_workspace
│   └── project_workspace_launcher
├── config/
│   ├── projects.example.json   # Example configuration
│   └── projects.json           # Local configuration (ignored by Git)
├── lib/
│   ├── browser.sh
│   ├── common.sh
│   ├── configuration.sh
│   ├── desktop.sh
│   ├── editor.sh
│   └── terminal.sh
├── docs/
│   ├── architecture.md
│   ├── common-engineering-principles.md
│   ├── engineering-principles.md
│   └── project-instructions.md
├── AGENTS.md
├── .gitignore
├── LICENSE
└── README.md
```

## Documentation

See the [architecture](docs/architecture.md) for component responsibilities, execution flow and current implementation limitations.

## License

This project is licensed under the MIT License.
