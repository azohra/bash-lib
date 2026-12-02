# bash-lib

A collection of bash functions for pretty printing. Works with bash 3.2 and
later, including the bash that ships with macOS, and under `set -euo pipefail`.

Copy `bash-lib.sh` into your project and source it:

```bash
source "$(dirname "$0")/bash-lib.sh"
```

## Functions

`announce MESSAGE [KIND]` prints a labelled line. `KIND` is `0` info (the
default), `1` info in pink, `2` warning, `3` user prompt or `4` error.
Backslash escapes in `MESSAGE`, such as `\n`, are interpreted.

```bash
announce "Building"           # [INFO] Building
announce "Disk almost full" 2 # [WARN] Disk almost full
```

`ask_permission QUESTION [DECLINE_MESSAGE]` asks a yes/no question and returns
`0` for yes, or `1` for no or end of input, printing `DECLINE_MESSAGE` as an
error when the answer is no. Set `auto_approve` to any non-empty value to
answer yes without asking.

```bash
ask_permission "Delete the cache?" "Keeping the cache" || exit 1
```

`run_task COMMAND [ARG...]` runs a command with its output discarded, shows a
spinner while it runs, and returns its exit status.

```bash
run_task make build || exit
```

The colour variables (`C_GREEN`, `C_PINK`, `C_BLUE`, `C_GOLD`, `C_CYAN`,
`C_BLACK`, `C_REG` to reset, and the backgrounds `B_WHITE`, `B_GREY`,
`B_BLUE_LIGHT`) hold escape sequences for your own output:

```bash
printf '%sready%s\n' "$C_GREEN" "$C_REG"
```
