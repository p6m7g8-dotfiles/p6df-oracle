# shellcheck shell=bash

# run from the module folder: P6_DFZ_SRC_P6M7G8_DOTFILES_DIR=.. TERM=xterm zsh t/oracle.sh

main() {

    ROOT=$(pwd)
    # p6common: inside the module folder (CI) or beside it
    local common="./p6common"
    [ -d "$common/lib" ] || common="../p6common"
    . "$common/lib/_bootstrap.sh"
    p6_bootstrap "$common"

    for f in "$ROOT"/lib/cmd.sh "$ROOT"/lib/cli/*.sh; do
        # shellcheck disable=SC1090
        . "$f"
    done

    local marker="s3cr3t-Pw-for-test"

    local tmp
    tmp=$(mktemp -d "${TMPDIR:-/tmp}/p6df-oracle.XXXXXX")
    if [ -z "$tmp" ] || [ ! -d "$tmp" ]; then
        echo "Bail out! no temp dir"
        return 1
    fi

    # stubs record their arguments, one per line, and do nothing else
    mkdir "$tmp/bin"
    local tool
    for tool in docker sqlplus; do
        printf '%s\n' '#!/bin/sh' "printf '%s\\n' \"\$@\" >> \"$tmp/$tool.args\"" >"$tmp/bin/$tool"
        chmod +x "$tmp/bin/$tool"
    done
    PATH="$tmp/bin:$PATH"

    p6_test_setup "8"

    p6_test_start "functions resolve"
    (
        local missing=""
        local fn
        for fn in p6df::modules::oracle::cli::build p6df::modules::oracle::cli::build::download \
            p6df::modules::oracle::cli::docker::build p6df::modules::oracle::cli::docker::run \
            p6df::modules::oracle::cmd::sql p6_date_point_now_epoch_seconds; do
            type "$fn" >/dev/null 2>&1 || missing="$missing $fn"
        done
        p6_test_assert_blank "$missing" "all functions resolve"
    )
    p6_test_finish

    p6_test_start "docker::run with a password"
    (
        ORACLE_PWD="$marker" p6df::modules::oracle::cli::docker::run >/dev/null 2>&1
        p6_test_assert_eq "$?" "0" "run: rc 0"
        local args
        args=$(cat "$tmp/docker.args")
        p6_test_assert_not_contains "$args" "$marker" "run: password not in docker args"
        p6_test_assert_contains "$args" "ORACLE_PWD" "run: variable name passed"
    )
    p6_test_finish

    p6_test_start "docker::run with an empty password"
    (
        rm -f "$tmp/docker.args"
        ORACLE_PWD="" p6df::modules::oracle::cli::docker::run >/dev/null 2>&1
        p6_test_assert_eq "$?" "1" "run empty: refused"
        p6_test_assert_file_not_exists "$tmp/docker.args" "run empty: docker not called"
    )
    p6_test_finish

    p6_test_start "cmd::sql"
    (
        ORACLE_PWD="" p6df::modules::oracle::cmd::sql >/dev/null 2>&1
        p6_test_assert_eq "$?" "1" "sql empty: refused"
        p6_test_assert_file_not_exists "$tmp/sqlplus.args" "sql empty: sqlplus not called"
    )
    p6_test_finish

    p6_test_teardown
    rm -rf "$tmp"
}

main "$@"
