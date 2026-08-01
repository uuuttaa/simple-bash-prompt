# simple-bash-prompt

A two-line bash prompt: the clock sits on the first line, the shortened
working directory and a marker on the second. The entry point is a small
`.bashrc` snippet, so nothing runs until you source it.

## Why

Long paths push the cursor far to the right, and a prompt that hides the
current time makes it hard to tell how long a command has been running.
This keeps both visible without a plugin manager.

## Behaviour

- First line prints the current time using `time_format` from the config.
- Second line prints the directory, trimmed to `max_depth` segments; deeper paths start with `.../`.
- `$HOME` is collapsed to `~` before trimming.
- A non-zero exit status is appended in brackets, for example `[1]`.
- An invalid `max_depth` value falls back to `3` instead of breaking the prompt.

## Usage

```sh
git clone https://github.com/uuuttaa/simple-bash-prompt
cd simple-bash-prompt
./install.sh
```

`install.sh` copies the scripts into `~/.simple-prompt` and appends one
source line to `~/.bashrc`. Open a new shell, or run `. ~/.bashrc`.

Manual setup:

```sh
. ./bashrc-snippet.sh
```

## Config

`config/prompt.json` holds three keys: `time_format`, `marker`, `max_depth`.

## Caveats

- Bash only; the snippet assumes `promptvars` is enabled, which is the default.
- `install.sh` does not edit other shells or prompt frameworks.
- The time is read on every render, so it is only as fresh as the last prompt.

## Tests

```sh
./tests/test_prompt.sh
```
