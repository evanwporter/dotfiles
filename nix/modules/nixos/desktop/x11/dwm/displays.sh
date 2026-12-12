#!/usr/bin/env bash
# Keep logind's normal lid policy unless an external display is connected.
inhibitor=
cleanup() {
    if [ -n "$inhibitor" ]; then
        kill "$inhibitor" 2>/dev/null || true
        wait "$inhibitor" 2>/dev/null || true
    fi
}
trap cleanup EXIT
trap 'exit 0' HUP INT TERM

previous=
while query=$(xrandr --query 2>/dev/null); do
    connected=$(printf '%s\n' "$query" | awk '$2 == "connected" {print $1}')
    internal=$(printf '%s\n' "$connected" | awk '/^(eDP|LVDS|DSI)/ {print; exit}')
    external=$(printf '%s\n' "$connected" | awk '!/^(eDP|LVDS|DSI)/')
    if [ -n "$external" ] && [ -n "$internal" ]; then
        if [ -z "$inhibitor" ]; then
            systemd-inhibit --what=handle-lid-switch --who=dwm \
                --why='External display connected' sleep infinity &
            inhibitor=$!
        fi
    else
        cleanup
        inhibitor=
    fi

    current=$connected
    if [ "$current" != "$previous" ]; then
        set --
        last=
        if [ -n "$internal" ] && [ -z "$external" ]; then
            set -- "$@" --output "$internal" --auto --primary
            last=$internal
        fi
        # Output names are whitespace-free; split the list into arguments.
        # shellcheck disable=SC2086
        for output in $external; do
            if [ -n "$last" ]; then
                set -- "$@" --output "$output" --auto --right-of "$last"
            else
                set -- "$@" --output "$output" --auto --primary
            fi
            last=$output
        done
        if [ -n "$external" ] && [ -n "$internal" ]; then
            set -- "$@" --output "$internal" --off
        fi
        if [ "$#" -gt 0 ] && xrandr "$@"; then
            previous=$current
        fi
    fi
    sleep 2
done
