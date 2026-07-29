#!/usr/bin/env bash

###############################################################################
# Configuration State
###############################################################################

PROJECT_JSON=""

###############################################################################
# Configuration Validation
###############################################################################

validate_configuration_dependencies() {
    require_command jq
}

validate_required_value() {
    local value="$1"
    local error_message="$2"

    [[ -n "$value" && "$value" != "null" ]] ||
        error "$error_message"
}

###############################################################################
# Project Loading
###############################################################################

load_project() {
    local configuration_file="$1"
    local project_name="$2"

    require_file "$configuration_file"
    validate_configuration_dependencies

    PROJECT_JSON="$(
        jq -c \
            --arg project_name "$project_name" \
            '.projects[] | select(.name == $project_name)' \
            "$configuration_file"
    )"

    [[ -n "$PROJECT_JSON" ]] ||
        error "Project not found: $project_name"

    validate_loaded_project
}

###############################################################################
# Loaded Project Validation
###############################################################################

validate_loaded_project() {
    local project_name
    local project_directory
    local workspace_file
    local project_virtual_desktop
    local terminal_title
    local editor_command
    local github_url
    local jira_url

    project_name="$(get_project_name)"
    project_directory="$(get_project_directory)"
    workspace_file="$(get_workspace_file)"
    project_virtual_desktop="$(get_virtual_desktop)"
    terminal_title="$(get_terminal_title)"
    editor_command="$(get_editor_command)"
    github_url="$(get_github_url)"
    jira_url="$(get_jira_url)"

    validate_required_value \
        "$project_name" \
        "Project name is missing."

    validate_required_value \
        "$project_directory" \
        "Project directory is missing for: $project_name"

    validate_required_value \
        "$workspace_file" \
        "Workspace file is missing for: $project_name"

    validate_required_value \
        "$project_virtual_desktop" \
        "Virtual desktop is missing for: $project_name"

    validate_required_value \
        "$terminal_title" \
        "Terminal title is missing for: $project_name"

    validate_required_value \
        "$editor_command" \
        "Editor command is missing for: $project_name"

    validate_required_value \
        "$github_url" \
        "GitHub URL is missing for: $project_name"

    validate_required_value \
        "$jira_url" \
        "Jira URL is missing for: $project_name"

    require_directory "$project_directory"
    require_file "$workspace_file"
    require_command "$editor_command"
}

###############################################################################
# Configuration Accessors
###############################################################################

get_project_name() {
    jq -r '.name' <<<"$PROJECT_JSON"
}

get_project_directory() {
    jq -r '.directory' <<<"$PROJECT_JSON"
}

get_workspace_file() {
    jq -r '.workspace' <<<"$PROJECT_JSON"
}

get_virtual_desktop() {
    jq -r '.virtualDesktop' <<<"$PROJECT_JSON"
}

get_terminal_title() {
    jq -r '.terminalTitle' <<<"$PROJECT_JSON"
}

get_editor_command() {
    jq -r '.editor.command' <<<"$PROJECT_JSON"
}

get_github_url() {
    jq -r '.browser.github' <<<"$PROJECT_JSON"
}

get_jira_url() {
    jq -r '.browser.jira' <<<"$PROJECT_JSON"
}
