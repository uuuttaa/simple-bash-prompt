#!/usr/bin/env bash
# Assertion harness for prompt.sh. No external test runner required.

set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
. "${root}/prompt.sh"

failures=0

check_equal() {
    local label="$1"
    local expected="$2"
    local actual="$3"
    if [ "$expected" = "$actual" ]; then
        printf 'ok   %s\n' "$label"
    else
        printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$label" "$expected" "$actual"
        failures=$((failures + 1))
    fi
}

test_home_collapses() {
    local result
    result="$(sp_short_dir "$HOME" 3)"
    check_equal "home collapses to tilde" "~" "$result"
}

test_deep_path_trims() {
    local result
    result="$(sp_short_dir "/var/log/nginx/access" 2)"
    check_equal "deep path keeps two segments" ".../nginx/access" "$result"
}

test_shallow_path_kept() {
    local result
    result="$(sp_short_dir "/usr/local" 4)"
    check_equal "shallow path stays intact" "/usr/local" "$result"
}

test_depth_validation() {
    if sp_validate_depth "0"; then
        check_equal "zero depth rejected" "rejected" "accepted"
    else
        check_equal "zero depth rejected" "rejected" "rejected"
    fi
    if sp_validate_depth "abc"; then
        check_equal "text depth rejected" "rejected" "accepted"
    else
        check_equal "text depth rejected" "rejected" "rejected"
    fi
    if sp_validate_depth "4"; then
        check_equal "numeric depth accepted" "accepted" "accepted"
    else
        check_equal "numeric depth accepted" "accepted" "rejected"
    fi
}

test_config_roundtrip() {
    local file
    file="$(mktemp)"
    printf '{\n  "marker": "$",\n  "max_depth": "5"\n}\n' > "$file"
    sp_load_config "$file"
    check_equal "marker loaded" "$" "$SP_PROMPT_MARKER"
    check_equal "depth loaded" "5" "$SP_PROMPT_MAX_DEPTH"
    rm -f "$file"
    SP_PROMPT_MARKER=">"
    SP_PROMPT_MAX_DEPTH="3"
}

test_render_shape() {
    local output lines
    SP_PROMPT_TIME_FORMAT="%H:%M"
    output="$(sp_render 0)"
    lines="$(printf '%s\n' "$output" | wc -l | tr -d ' ')"
    check_equal "render returns two lines" "2" "$lines"
}

test_render_status_suffix() {
    local output
    output="$(sp_render 2)"
    case "$output" in
        *"[2] "*) check_equal "status suffix present" "yes" "yes" ;;
        *) check_equal "status suffix present" "yes" "no" ;;
    esac
}

test_home_collapses
test_deep_path_trims
test_shallow_path_kept
test_depth_validation
test_config_roundtrip
test_render_shape
test_render_status_suffix

if [ "$failures" -eq 0 ]; then
    printf 'all checks passed\n'
    exit 0
fi
printf '%s check(s) failed\n' "$failures"
exit 1
