#!/usr/bin/env bash

###############################################################################
# KWin Virtual Desktop Configuration
###############################################################################

KWIN_SERVICE="org.kde.KWin"
VIRTUAL_DESKTOP_MANAGER_PATH="/VirtualDesktopManager"
VIRTUAL_DESKTOP_MANAGER_INTERFACE="org.kde.KWin.VirtualDesktopManager"

###############################################################################
# Virtual Desktop Lookup
###############################################################################

get_virtual_desktop_id() {
    local desktop_name="$1"
    local output
    local desktop_number
    local desktop_id
    local configured_name

    output="$(
        busctl --user get-property \
            "$KWIN_SERVICE" \
            "$VIRTUAL_DESKTOP_MANAGER_PATH" \
            "$VIRTUAL_DESKTOP_MANAGER_INTERFACE" \
            desktops
    )"

    while read -r desktop_number desktop_id configured_name; do
        desktop_id="${desktop_id#\"}"
        desktop_id="${desktop_id%\"}"

        configured_name="${configured_name#\"}"
        configured_name="${configured_name%\"}"

        if [[ "$configured_name" == "$desktop_name" ]]; then
            printf '%s\n' "$desktop_id"
            return 0
        fi
    done < <(
        grep -oE '[0-9]+ "[^"]+" "[^"]+"' <<<"$output"
    )

    return 1
}

###############################################################################
# Virtual Desktop Creation
###############################################################################

get_virtual_desktop_count() {
    busctl --user get-property \
        "$KWIN_SERVICE" \
        "$VIRTUAL_DESKTOP_MANAGER_PATH" \
        "$VIRTUAL_DESKTOP_MANAGER_INTERFACE" \
        count |
        awk '{print $2}'
}

create_virtual_desktop() {
    local desktop_name="$1"
    local desktop_count

    desktop_count="$(get_virtual_desktop_count)"

    [[ "$desktop_count" =~ ^[0-9]+$ ]] ||
        error "Unable to determine the current virtual desktop count."

    busctl --user call \
        "$KWIN_SERVICE" \
        "$VIRTUAL_DESKTOP_MANAGER_PATH" \
        "$VIRTUAL_DESKTOP_MANAGER_INTERFACE" \
        createDesktop \
        us \
        "$desktop_count" \
        "$desktop_name" \
        >/dev/null
}

###############################################################################
# Virtual Desktop Switching
###############################################################################

get_current_virtual_desktop_id() {
    local output

    output="$(
        busctl --user get-property \
            "$KWIN_SERVICE" \
            "$VIRTUAL_DESKTOP_MANAGER_PATH" \
            "$VIRTUAL_DESKTOP_MANAGER_INTERFACE" \
            current
    )"

    output="${output#s }"
    output="${output#\"}"
    output="${output%\"}"

    printf '%s\n' "$output"
}

wait_for_virtual_desktop() {
    local expected_desktop_id="$1"
    local current_desktop_id
    local attempt

    for ((attempt = 1; attempt <= 20; attempt++)); do
        current_desktop_id="$(get_current_virtual_desktop_id)"

        if [[ "$current_desktop_id" == "$expected_desktop_id" ]]; then
            return 0
        fi

        sleep 0.1
    done

    error "Timed out while switching virtual desktops."
}

switch_virtual_desktop() {
    local desktop_id="$1"

    busctl --user set-property \
        "$KWIN_SERVICE" \
        "$VIRTUAL_DESKTOP_MANAGER_PATH" \
        "$VIRTUAL_DESKTOP_MANAGER_INTERFACE" \
        current \
        s \
        "$desktop_id" \
        >/dev/null

    wait_for_virtual_desktop "$desktop_id"
}

###############################################################################
# Virtual Desktop Preparation
###############################################################################

prepare_virtual_desktop() {
    local project_name
    local desktop_name
    local desktop_id
    local current_desktop_id

    require_command busctl

    project_name="$(get_project_name)"
    desktop_name="$(get_virtual_desktop)"
    current_desktop_id="$(get_current_virtual_desktop_id)"

    if desktop_id="$(get_virtual_desktop_id "$desktop_name")"; then
        info "Switching to virtual desktop ${desktop_name}..."
    else
        info "Creating virtual desktop ${desktop_name}..."

        create_virtual_desktop "$desktop_name"

        desktop_id="$(get_virtual_desktop_id "$desktop_name")" ||
            error "Unable to locate virtual desktop after creation: $desktop_name"
    fi

    if [[ "$current_desktop_id" == "$desktop_id" ]]; then
        VIRTUAL_DESKTOP_CHANGED=false
    else
        VIRTUAL_DESKTOP_CHANGED=true
    fi

    switch_virtual_desktop "$desktop_id"

    info "Virtual desktop ready for ${project_name}."
}
