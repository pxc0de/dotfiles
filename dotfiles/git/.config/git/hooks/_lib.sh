# Shared code for the global git hooks in this folder. Each hook sets HOOK,
# then sources this file.
#
# A repo counts as a work repo when its git folder is under ~/code/work/, the
# same test git's includeIf uses. ~/.config/git/work holds the work identity
# and org. setup.sh writes it on a work Mac, so nothing work-specific lives in
# the public dotfiles repo.

set -euo pipefail

# Apps such as editors run hooks without the shell's PATH.
PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

readonly WORK_ROOT="$HOME/code/work"
readonly WORK_FILE="$HOME/.config/git/work"
readonly MAIN_FILE="$HOME/.config/git/config"

fail() {
    printf '\033[0;31mgit %s hook:\033[0m %s\n' "$HOOK" "$1" >&2
    shift
    local line
    for line in "$@"; do printf '  %s\n' "$line" >&2; done
    exit 1
}

common_dir() { git rev-parse --path-format=absolute --git-common-dir; }

is_work() { [[ "$(common_dir)/" == "$WORK_ROOT/"* ]]; }

is_ref_clone() { [[ "$(common_dir)/" == "$WORK_ROOT/refs/"* ]]; }

work_value() { git config --file "$WORK_FILE" "$1" 2>/dev/null || true; }

main_value() { git config --file "$MAIN_FILE" "$1" 2>/dev/null || true; }

# The GitHub owner of origin, in lower case, or nothing for other remotes.
origin_owner() {
    local url
    url="$(git remote get-url origin 2>/dev/null)" || return 0
    if [[ "$url" =~ github\.com[:/]+([^/]+)/ ]]; then
        printf '%s' "${BASH_REMATCH[1]}" | tr '[:upper:]' '[:lower:]'
    fi
}

is_main_branch() { [[ "$1" == main || "$1" == master ]]; }

# Runs the repo's own hook of the same name, which core.hooksPath would
# otherwise skip. Pass the saved stdin file as the first argument, or "".
run_repo_hook() {
    local stdin_file="$1" hook
    shift
    hook="$(common_dir)/hooks/$HOOK"
    [[ -x "$hook" ]] || return 0
    if [[ -n "$stdin_file" ]]; then
        "$hook" "$@" <"$stdin_file"
    else
        "$hook" "$@"
    fi
}
