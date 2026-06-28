# shellcheck shell=bash
# Source this file from ~/.bashrc to enable the two-line prompt.

SP_PROMPT_ROOT="${SP_PROMPT_ROOT:-$HOME/.simple-prompt}"

if [ -r "${SP_PROMPT_ROOT}/prompt.sh" ]; then
    # shellcheck source=/dev/null
    . "${SP_PROMPT_ROOT}/prompt.sh"
    sp_load_config "${SP_PROMPT_ROOT}/config/prompt.json"
    sp_enable
else
    printf 'simple-prompt: cannot find %s\n' "${SP_PROMPT_ROOT}/prompt.sh" >&2
fi
