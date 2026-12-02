#!/usr/bin/env bats

setup() {
    # shellcheck source=bash-lib.sh
    source "$BATS_TEST_DIRNAME/../bash-lib.sh"
}

@test "announce defaults to info" {
    run announce "Hello World!"
    [ "$output" = $'\r\e[32m[INFO]\e[0;39m Hello World!\e[0;39m' ]
}

@test "announce prints an error, keeping % literal" {
    run announce "100% broken" 4
    [ "$output" = $'\r\e[35m[ERRO]\e[0;39m 100% broken\e[0;39m' ]
}

@test "ask_permission accepts yes" {
    run ask_permission "Continue?" <<< "y"
    [ "$status" -eq 0 ]
}

@test "ask_permission declines with the decline message" {
    run ask_permission "Continue?" "Stopped" <<< "n"
    [ "$status" -eq 1 ]
    [[ "$output" == *"[ERRO]"*"Stopped"* ]]
}

@test "ask_permission re-asks until it gets y or n" {
    run ask_permission "Continue?" <<< $'maybe\ny'
    [ "$status" -eq 0 ]
    [[ "$output" == *"Please enter y or n"* ]]
}

@test "ask_permission declines at end of input" {
    run ask_permission "Continue?" < /dev/null
    [ "$status" -eq 1 ]
}

@test "ask_permission honours auto_approve" {
    auto_approve=1 run ask_permission "Continue?" < /dev/null
    [ "$status" -eq 0 ]
    [[ "$output" == *"y (auto)"* ]]
}

@test "run_task passes arguments intact and reports success" {
    run run_task test "a b" = "a b"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Done!"* ]]
}

@test "run_task returns the command's exit status" {
    run run_task sh -c 'exit 7'
    [ "$status" -eq 7 ]
    [[ "$output" == *"Failed with status 7"* ]]
}

@test "the library works under strict mode" {
    run /bin/bash -euo pipefail -c 'source "$1"/../bash-lib.sh; announce hi; ask_permission ok <<< y; run_task true' _ "$BATS_TEST_DIRNAME"
    [ "$status" -eq 0 ]
}
