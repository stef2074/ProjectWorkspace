#!/usr/bin/env bash

###############################################################################
# Project Tab Detection
###############################################################################

find_project_tab() {
    local terminal_title
    local session_id
    local session_title

    terminal_title="$(get_terminal_title)"

    while IFS= read -r session_id; do
        [[ -n "$session_id" ]] || continue

        session_title="$(
            qdbus \
                "$KONSOLE_DBUS_SERVICE" \
                "/Sessions/$session_id" \
                org.kde.konsole.Session.title \
                1 \
                2>/dev/null
        )"

        if [[ "$session_title" == "$terminal_title" ]]; then
            printf '%s\n' "$session_id"
            return 0
        fi
    done < <(
        qdbus \
            "$KONSOLE_DBUS_SERVICE" \
            "$KONSOLE_DBUS_WINDOW" \
            org.kde.konsole.Window.sessionList
    )

    return 1
}

###############################################################################
# Project Tab Creation
###############################################################################

create_project_tab() {
    local project_directory="$1"
    local terminal_title="$2"
    local session_id

    session_id="$(
        qdbus \
            "$KONSOLE_DBUS_SERVICE" \
            "$KONSOLE_DBUS_WINDOW" \
            org.kde.konsole.Window.newSession \
            "" \
            "$project_directory"
    )"

    [[ -n "$session_id" ]] ||
        error "Failed to create Konsole tab."

    qdbus \
        "$KONSOLE_DBUS_SERVICE" \
        "/Sessions/$session_id" \
        org.kde.konsole.Session.setTitle \
        1 \
        "$terminal_title" \
        >/dev/null

    qdbus \
        "$KONSOLE_DBUS_SERVICE" \
        "/Sessions/$session_id" \
        org.kde.konsole.Session.setTabTitleFormat \
        0 \
        "$terminal_title" \
        >/dev/null

    qdbus \
        "$KONSOLE_DBUS_SERVICE" \
        "$KONSOLE_DBUS_WINDOW" \
        org.kde.konsole.Window.setCurrentSession \
        "$session_id" \
        >/dev/null
}

###############################################################################
# Terminal Window Creation
###############################################################################

create_terminal_window() {
    local project_directory="$1"
    local terminal_title="$2"

    require_command konsole

    konsole \
        --separate \
        --workdir "$project_directory" \
        --title "$terminal_title" \
        >/dev/null 2>&1 &
}

###############################################################################
# Terminal Launching
###############################################################################

launch_terminal() {
    local project_directory
    local project_name
    local terminal_title
    local project_session_id

    project_directory="$(get_project_directory)"
    project_name="$(get_project_name)"
    terminal_title="$(get_terminal_title)"

    if [[ "${VIRTUAL_DESKTOP_CHANGED:-false}" != true &&
          -n "${KONSOLE_DBUS_SERVICE:-}" &&
          -n "${KONSOLE_DBUS_WINDOW:-}" ]] &&
        command_exists qdbus; then

        if project_session_id="$(find_project_tab)"; then
            info "Terminal already running for ${project_name}."

            qdbus \
                "$KONSOLE_DBUS_SERVICE" \
                "$KONSOLE_DBUS_WINDOW" \
                org.kde.konsole.Window.setCurrentSession \
                "$project_session_id" \
                >/dev/null

            return 0
        fi

        info "Launching terminal tab for ${project_name}..."

        create_project_tab \
            "$project_directory" \
            "$terminal_title"

        return 0
    fi

    info "Launching terminal window for ${project_name}..."

    create_terminal_window \
        "$project_directory" \
        "$terminal_title"
}
