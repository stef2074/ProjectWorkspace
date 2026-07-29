#!/usr/bin/env bash

###############################################################################
# Logging
###############################################################################

info() {
    printf '[INFO] %s\n' "$1"
}

error() {
    printf '[ERROR] %s\n' "$1" >&2
    exit 1
}

###############################################################################
# Command Validation
###############################################################################

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

require_command() {
    local command_name="$1"

    command_exists "$command_name" ||
        error "Required command not found: $command_name"
}

###############################################################################
# File and Directory Validation
###############################################################################

require_file() {
    local file_path="$1"

    [[ -f "$file_path" ]] ||
        error "Required file not found: $file_path"
}

require_directory() {
    local directory_path="$1"

    [[ -d "$directory_path" ]] ||
        error "Required directory not found: $directory_path"
}

###############################################################################
# External Command Execution
###############################################################################

run_command() {
    local failure_message="$1"
    shift

    local command_output

    command_output="$(mktemp)" ||
        error "Unable to create a temporary output file."

    if "$@" >"$command_output" 2>&1; then
        rm -f "$command_output"
        return 0
    fi

    while IFS= read -r output_line; do
        [[ -n "$output_line" ]] &&
            printf '[ERROR] %s\n' "$output_line" >&2
    done <"$command_output"

    rm -f "$command_output"
    error "$failure_message"
}
