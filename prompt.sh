# shellcheck shell=bash
# Two-line prompt: clock on the first line, shortened directory on the second.

SP_PROMPT_TIME_FORMAT="${SP_PROMPT_TIME_FORMAT:-%H:%M:%S}"
SP_PROMPT_MAX_DEPTH="${SP_PROMPT_MAX_DEPTH:-3}"
SP_PROMPT_MARKER="${SP_PROMPT_MARKER:->}"
SP_PROMPT_LOADED=1

sp_now() {
    date +"${SP_PROMPT_TIME_FORMAT}"
}

sp_validate_depth() {
    local value="$1"
    case "$value" in
        ''|*[!0-9]*) return 1 ;;
    esac
    [ "$value" -ge 1 ] && [ "$value" -le 8 ]
}

sp_short_dir() {
    local path="${1:-$PWD}"
    local depth="${2:-$SP_PROMPT_MAX_DEPTH}"
    local rest count
    if ! sp_validate_depth "$depth"; then
        depth=3
    fi
    case "$path" in
        "$HOME") printf '~\n'; return 0 ;;
        "$HOME"/*) path="~${path#"$HOME"}" ;;
    esac
    rest="$path"
    count=0
    while [ "$count" -lt "$depth" ]; do
        case "$rest" in
            */*) rest="${rest#*/}" ;;
            *) break ;;
        esac
        count=$((count + 1))
    done
    if [ "$count" -ge "$depth" ] && [ -n "$rest" ]; then
        printf '.../%s\n' "$rest"
    else
        printf '%s\n' "$path"
    fi
}

sp_config_value() {
    local key="$1"
    local file="$2"
    [ -r "$file" ] || return 1
    grep -m 1 "$key" "$file" | cut -d'"' -f4
}

sp_load_config() {
    local file="$1"
    local value
    value="$(sp_config_value time_format "$file")"
    if [ -n "$value" ]; then
        SP_PROMPT_TIME_FORMAT="$value"
    fi
    value="$(sp_config_value marker "$file")"
    if [ -n "$value" ]; then
        SP_PROMPT_MARKER="$value"
    fi
    value="$(sp_config_value max_depth "$file")"
    if sp_validate_depth "$value"; then
        SP_PROMPT_MAX_DEPTH="$value"
    fi
    return 0
}

sp_render() {
    local status="${1:-0}"
    local clock directory
    case "$status" in
        ''|*[!0-9]*) status=0 ;;
    esac
    clock="$(sp_now)"
    directory="$(sp_short_dir "$PWD" "$SP_PROMPT_MAX_DEPTH")"
    printf '%s\n' "$clock"
    if [ "$status" -ne 0 ]; then
        printf '%s %s[%s] ' "$directory" "$SP_PROMPT_MARKER" "$status"
    else
        printf '%s %s ' "$directory" "$SP_PROMPT_MARKER"
    fi
}

sp_enable() {
    PS1='$(sp_render $?)'
}

sp_disable() {
    PS1='\u@\h:\w\$ '
}
