#!/usr/bin/env bash
# Install the prompt into ~/.simple-prompt and wire one line into ~/.bashrc.

set -euo pipefail

src_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target="${SP_PROMPT_ROOT:-$HOME/.simple-prompt}"
bashrc="${HOME}/.bashrc"

usage() {
    printf 'usage: %s [--target DIR]\n' "$(basename "$0")"
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --target)
            if [ "$#" -lt 2 ]; then
                usage >&2
                exit 2
            fi
            target="$2"
            shift 2
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        *)
            printf 'unknown option: %s\n' "$1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

mkdir -p "${target}/config"
install -m 0644 "${src_dir}/prompt.sh" "${target}/prompt.sh"
install -m 0644 "${src_dir}/bashrc-snippet.sh" "${target}/bashrc-snippet.sh"
install -m 0644 "${src_dir}/config/prompt.json" "${target}/config/prompt.json"

source_line=". \"${target}/bashrc-snippet.sh\""
touch "$bashrc"
if grep -Fqx "$source_line" "$bashrc"; then
    printf 'already present in %s\n' "$bashrc"
else
    printf '%s\n' "$source_line" >> "$bashrc"
    printf 'added source line to %s\n' "$bashrc"
fi
printf 'installed prompt files to %s\n' "$target"
