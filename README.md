# Project Workspace

Project Workspace is a Bash utility for KDE Plasma 6 that prepares a software development workspace with a single command.

For each configured project, it can:

- Create or switch to a KDE virtual desktop
- Open the project in Visual Studio Code
- Open a Konsole window or tab
- Launch Google Chrome with project-specific GitHub and Jira pages

The goal is to eliminate repetitive setup tasks and make switching between projects nearly instantaneous.

---

## Features

- Simple JSON-based project configuration
- Automatic virtual desktop creation
- Automatic virtual desktop switching
- Opens a Visual Studio Code workspace
- Reuses existing Konsole tabs when appropriate
- Opens project-specific GitHub and Jira pages
- Modular Bash implementation
- Minimal external dependencies

---

## Requirements

Tested on:

- Fedora Linux 44
- KDE Plasma 6

Required applications:

- Bash
- busctl
- qdbus
- jq
- kdialog
- Visual Studio Code
- Konsole
- Google Chrome

---

## Directory Structure

```text
ProjectWorkspace/
├── bin/
│   ├── project_workspace
│   └── project_workspace_launcher
├── config/
│   └── projects.example.json
├── lib/
│   ├── browser.sh
│   ├── common.sh
│   ├── configuration.sh
│   ├── desktop.sh
│   ├── editor.sh
│   └── terminal.sh
├── .gitignore
├── LICENSE
└── README.md
```

---

## Installation

Clone the repository.

```bash
git clone https://github.com/stef2074/ProjectWorkspace.git
cd ProjectWorkspace
```

Copy the example configuration.

```bash
cp config/projects.example.json config/projects.json
```

The `projects.json` file is intentionally excluded from version control because it contains user-specific paths and project information.

Edit `config/projects.json` to match your environment.

Make the launchers executable.

```bash
chmod +x bin/project_workspace
chmod +x bin/project_workspace_launcher
```

(Optional) Add the `bin` directory to your `PATH`, or create symbolic links so the commands are available from anywhere.

Example:

```bash
sudo ln -s "$PWD/bin/project_workspace" \
    /usr/local/bin/project_workspace

sudo ln -s "$PWD/bin/project_workspace_launcher" \
    /usr/local/bin/project_workspace_launcher
```

---

## Configuration

One or more projects can be defined in `config/projects.json`.

Each project is represented by a JSON object containing:

- Project name
- Project directory
- Visual Studio Code workspace
- Virtual desktop
- Konsole tab title
- Editor command
- GitHub URL
- Jira URL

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
        "github": "https://github.com/your-user/ExampleProject",
        "jira": "https://jira.example.com"
      }
    }
  ]
}
```

Replace the example values with paths, URLs, and project information appropriate for your environment.

---

## Usage

Launch a project directly.

```bash
project_workspace ExampleProject
```

Or launch the graphical project selector.

```bash
project_workspace_launcher
```

---

## Supported Applications

Current version supports:

- KDE Plasma virtual desktops
- Visual Studio Code
- Konsole
- Google Chrome

---

## Future Enhancements

- Support additional editors
- Support additional browsers
- Support additional terminal emulators
- Custom project startup commands

---

## License

This project is licensed under the MIT License. See the `LICENSE` file for details.
