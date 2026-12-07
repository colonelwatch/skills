#!/bin/bash
# Checks that a stack of branches is ready to have its PRs described.
# Usage: check_stack.sh REMOTE BASE BRANCH...  (branches bottom to top)
# Prints "<branch>\t<commits over the branch below>\t<ok or the problem>"
# per branch above the base (the base gets a line only if it fails).
# Exits 1 if any branch is not ready, or if the remote can't be fetched or
# its PRs listed, and 2 on bad usage. Needs `gh` for the PRs' bases.

set -eu

status=0  # set to 1 by __fail; main returns it


# records that a branch is not ready
__fail() {
    printf '%s\t-\t%s\n' "$1" "$2"
    status=1
}


main() {
    if [ "$#" -lt 3 ]; then
        echo "usage: $0 REMOTE BASE BRANCH..." >&2
        return 2
    fi
    local remote="$1"
    local below="$2"
    shift 2
    if ! git rev-parse --git-dir >/dev/null 2>&1; then
        echo "not a git repository" >&2
        return 1
    fi
    # untracked files are not part of any branch being described
    if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
        echo "working tree is not clean" >&2
        return 1
    fi
    # --prune, so a branch deleted on the remote reads as "not on" it
    if ! git fetch --quiet --prune "$remote"; then
        echo "cannot fetch $remote" >&2
        return 1
    fi

    local branch local_ref remote_ref
    for branch in "$below" "$@"; do
        local_ref="refs/heads/$branch"
        remote_ref="refs/remotes/$remote/$branch"
        if ! git rev-parse --verify --quiet "$remote_ref" >/dev/null; then
            __fail "$branch" "not on $remote"
        elif ! git rev-parse --verify --quiet "$local_ref" >/dev/null; then
            __fail "$branch" "not a local branch"
        elif [ "$(git rev-parse "$local_ref")" \
            != "$(git rev-parse "$remote_ref")" ]; then
            __fail "$branch" "differs from $remote/$branch"
        fi
    done
    if [ "$status" -ne 0 ]; then
        return "$status"
    fi

    # open PRs as "<head> <base>" lines, to check each one's base; --limit,
    # as gh lists only 30 by default
    local prs
    if ! prs="$(gh pr list --state open --limit 1000 \
        --json headRefName,baseRefName \
        --jq '.[] | "\(.headRefName) \(.baseRefName)"')"; then
        echo "cannot list the PRs" >&2
        return 1
    fi

    local ahead pr_base
    for branch in "$@"; do
        pr_base="$(printf '%s\n' "$prs" \
            | awk -v head="$branch" '$1 == head { print $2 }')"
        if [ -n "$pr_base" ] && [ "$pr_base" != "$below" ]; then
            __fail "$branch" "its PR's base is $pr_base, not $below"
            below="$branch"
            continue
        fi
        if ! git merge-base --is-ancestor "refs/heads/$below" \
            "refs/heads/$branch"; then
            __fail "$branch" "not based on the tip of $below"
            below="$branch"
            continue
        fi
        ahead="$(git rev-list --count "refs/heads/$below..refs/heads/$branch")"
        if [ "$ahead" -eq 0 ]; then
            __fail "$branch" "no commits over $below"
        else
            printf '%s\t%s\tok\n' "$branch" "$ahead"
        fi
        below="$branch"
    done
    return "$status"
}


main "$@"
