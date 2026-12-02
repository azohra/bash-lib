#!/usr/bin/env bash
# Pretty-printing helpers for bash scripts. Source this file; it defines
# functions and colour variables and runs nothing.

export C_GREEN=$'\e[32m'
export C_PINK=$'\e[35m'
export C_BLUE=$'\e[94m'
export C_GOLD=$'\e[33m'
export C_CYAN=$'\e[36m'
export C_REG=$'\e[0;39m'
export C_BLACK=$'\e[30m'
export B_WHITE=$'\e[107m'
export B_GREY=$'\e[47m'
export B_BLUE_LIGHT=$'\e[104m'

# announce MESSAGE [KIND]
# KIND: 0 info (default), 1 info (pink), 2 warn, 3 user, 4 error.
# Backslash escapes in MESSAGE, such as \n, are interpreted.
announce () {
    local colour label
    case "${2:-0}" in
        1) colour=$C_PINK label=INFO ;;
        2) colour=$C_GOLD label=WARN ;;
        3) colour=$C_CYAN label=USER ;;
        4) colour=$C_PINK label=ERRO ;;
        *) colour=$C_GREEN label=INFO ;;
    esac
    printf '\r%s[%s]%s %b%s\n' "$colour" "$label" "$C_REG" "$1" "$C_REG"
}

# ask_permission QUESTION [DECLINE_MESSAGE]
# Returns 0 on yes, 1 on no or end of input. A non-empty $auto_approve answers yes.
ask_permission () {
    local ans
    printf '\r%s[USER]%s %b (y/n): ' "$C_CYAN" "$C_REG" "$1"
    while true; do
        if [ -n "${auto_approve:-}" ]; then
            ans=y
            echo "y (auto)"
        elif ! read -r ans; then
            echo
            return 1
        fi
        case "$ans" in
            [yY]*) return 0 ;;
            [nN]*) [ -n "${2:-}" ] && announce "$2" 4; return 1 ;;
            *) printf '\r%s[USER]%s Please enter y or n (y/n): ' "$C_CYAN" "$C_REG" ;;
        esac
    done
}

# run_task COMMAND [ARG...]
# Runs the command with its output discarded, shows a spinner until it ends,
# and returns its exit status.
run_task () {
    local frames=(".   " "..  " "... " "....") i=0 status=0 pid
    "$@" >/dev/null 2>&1 &
    pid=$!
    while kill -0 "$pid" 2>/dev/null; do
        printf '\r%s[INFO]%s %s' "$C_GREEN" "$C_REG" "${frames[i]}"
        i=$(( (i + 1) % ${#frames[@]} ))
        sleep 0.1
    done
    wait "$pid" || status=$?
    if [ "$status" -eq 0 ]; then
        announce "Done!"
    else
        announce "Failed with status $status" 4
    fi
    return "$status"
}
