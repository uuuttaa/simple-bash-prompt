#!/usr/bin/env bash
# Focused checks for the exit status suffix in sp_render.

set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
. "${root}/prompt.sh"

failures=0

report() {
    if [ "$2" = "$3" ]; then
        printf 'ok   %s\n' "$1"
    else
        printf 'FAIL %s\n' "$1"
        failures=$((failures + 1))
    fi
}

SP_PROMPT_TIME_FORMAT="%H:%M"

clean="$(sp_render 0)"
case "$clean" in
    *"["*) report "clean exit has no bracket" "no bracket" "bracket" ;;
    *) report "clean exit has no bracket" "no bracket" "no bracket" ;;
esac

broken="$(sp_render 7)"
case "$broken" in
    *"[7] "*) report "exit seven is shown" "shown" "shown" ;;
    *) report "exit seven is shown" "shown" "missing" ;;
esac

if [ "$failures" -eq 0 ]; then
    printf 'status suffix checks passed\n'
    exit 0
fi
printf '%s check(s) failed\n' "$failures"
exit 1
