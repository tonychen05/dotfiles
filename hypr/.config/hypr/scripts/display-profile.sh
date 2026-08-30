#!/usr/bin/env bash

set -euo pipefail

internal_output="eDP-1"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
rofi_theme="$config_dir/rofi/style.rasi"

notify() {
    notify-send "Display profile" "$1"
}

require_hyprland() {
    hyprctl -j monitors all >/dev/null 2>&1 || {
        notify "Unable to query Hyprland monitors."
        exit 1
    }
}

external_outputs() {
    hyprctl -j monitors all | jq -r --arg internal "$internal_output" '
        .[] | select(.name != $internal) | .name
    '
}

read_externals() {
    mapfile -t externals < <(external_outputs)
}

enable_internal() {
    hyprctl eval 'hl.monitor({ output = "eDP-1", disabled = false, mode = "highres", position = "0x0", scale = 1 })'
}

enable_external() {
    local output="$1"
    local position="$2"

    hyprctl eval "hl.monitor({ output = \"$output\", disabled = false, mode = \"preferred\", position = \"$position\", scale = 1 })"
}

disable_output() {
    local output="$1"

    hyprctl eval "hl.monitor({ output = \"$output\", disabled = true })"
}

present() {
    read_externals
    if ((${#externals[@]} == 0)); then
        notify "No external display is connected."
        return 1
    fi

    enable_internal
    for output in "${externals[@]}"; do
        enable_external "$output" "auto"
    done
    notify "Present: extended desktop enabled."
}

docked() {
    read_externals
    if ((${#externals[@]} == 0)); then
        notify "No external display is connected; keeping the laptop display enabled."
        enable_internal
        return 1
    fi

    for index in "${!externals[@]}"; do
        output="${externals[$index]}"
        position="auto"
        if ((index == 0)); then
            position="0x0"
        fi
        enable_external "$output" "$position"
    done
    disable_output "$internal_output"
    notify "Docked: external display only."
}

mirror() {
    read_externals
    if ((${#externals[@]} != 1)); then
        notify "Mirror requires exactly one external display."
        return 1
    fi

    enable_internal
    hyprctl eval "hl.monitor({ output = \"${externals[0]}\", disabled = false, mode = \"preferred\", position = \"0x0\", scale = 1, mirror = \"$internal_output\" })"
    notify "Mirror: external display mirrors the laptop."
}

laptop_only() {
    read_externals
    enable_internal
    for output in "${externals[@]}"; do
        disable_output "$output"
    done
    notify "Laptop display restored."
}

choose_profile() {
    choice=$(printf '%s\n' \
        'Present (extend)' \
        'Docked (external only)' \
        'Mirror laptop' |
        rofi -dmenu -i -p 'Display profile' -theme "$rofi_theme")

    case "$choice" in
        'Present (extend)') present ;;
        'Docked (external only)') docked ;;
        'Mirror laptop') mirror ;;
        '') exit 0 ;;
    esac
}

require_hyprland

case "${1:-menu}" in
    menu) choose_profile ;;
    present) present ;;
    docked) docked ;;
    mirror) mirror ;;
    lid-closed)
        read_externals
        if ((${#externals[@]} > 0)); then
            docked
        fi
        ;;
    lid-open)
        read_externals
        if ((${#externals[@]} > 0)); then
            present
        else
            laptop_only
        fi
        ;;
    *)
        echo "Usage: ${0##*/} {menu|present|docked|mirror|lid-closed|lid-open}" >&2
        exit 2
        ;;
esac
