#!/usr/bin/env bash

###############################################################################
# Browser Validation
###############################################################################

validate_browser_dependencies() {
    require_command google-chrome
}

###############################################################################
# Browser Launching
###############################################################################

launch_browser() {
    local project_name
    local github_url
    local jira_url

    project_name="$(get_project_name)"
    github_url="$(get_github_url)"
    jira_url="$(get_jira_url)"

    validate_browser_dependencies

    info "Launching browser for ${project_name}..."

    google-chrome \
        --new-window \
        "$github_url" \
        "$jira_url" \
        >/dev/null 2>&1 &
}
