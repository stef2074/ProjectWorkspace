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
    local -a browser_urls

    mapfile -t browser_urls < <(get_browser_urls)

    ((${#browser_urls[@]} > 0)) || return

    google-chrome \
        --new-window \
        "${browser_urls[@]}" \
        >/dev/null 2>&1 &
}
