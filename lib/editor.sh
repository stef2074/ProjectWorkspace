#!/usr/bin/env bash

###############################################################################
# Editor Detection
###############################################################################

editor_is_running() {
    local workspace_file

    workspace_file="$(get_workspace_file)"

    pgrep -af '^/usr/share/code/code' |
        grep -F -- "$workspace_file" >/dev/null
}

###############################################################################
# Editor Launching
###############################################################################

launch_editor() {
    local editor_command
    local project_name
    local workspace_file

    editor_command="$(get_editor_command)"
    project_name="$(get_project_name)"
    workspace_file="$(get_workspace_file)"

    require_command "$editor_command"

    if editor_is_running; then
        info "Editor already running for ${project_name}."
        return 0
    fi

    info "Launching editor for ${project_name}..."

    "$editor_command" \
        --new-window \
        "$workspace_file" \
        >/dev/null 2>&1 &
}
