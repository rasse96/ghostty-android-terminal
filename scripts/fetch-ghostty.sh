#!/bin/sh
# @scripter-id: custom.fetch-ghostty.sh
# @scripter-owner: platform
# @scripter-risk: MEDIUM
# @scripter-blast: LOCAL
# @scripter-timeout: 180
# @scripter-dry-run: false
# Fetch the Ghostty source at the commit our prebuilts are built from.
# Override GHOSTTY_SRC to choose the checkout location.
set -eu

GIT_TIMEOUT=${GIT_TIMEOUT:-180}
trap 'echo "Interrupted (SIGTERM)" >&2; exit 143' TERM
trap 'echo "Interrupted (SIGINT)" >&2; exit 130' INT

run_git() {
    if command -v timeout >/dev/null 2>&1; then
        timeout --signal=TERM --kill-after=10s "$GIT_TIMEOUT" git "$@"
    else
        git "$@"
    fi
}

GHOSTTY_COMMIT=5659cef41f4f2f7a478d0800a11836fa17e64d66
GHOSTTY_REPO=https://github.com/ghostty-org/ghostty

REPO_ROOT=$(cd "$(dirname "$0")/.." && pwd)
GHOSTTY_SRC=${GHOSTTY_SRC:-$REPO_ROOT/third_party/ghostty}

if [ ! -d "$GHOSTTY_SRC/.git" ]; then
    mkdir -p "$(dirname "$GHOSTTY_SRC")"
    run_git ls-remote --exit-code "$GHOSTTY_REPO" HEAD >/dev/null
    run_git clone "$GHOSTTY_REPO" "$GHOSTTY_SRC"
fi

cd "$GHOSTTY_SRC"
if [ -n "$(git status --porcelain)" ]; then
    echo "Error: $GHOSTTY_SRC working tree is dirty; aborting fetch/checkout." >&2
    exit 1
fi
run_git ls-remote --exit-code origin HEAD >/dev/null
run_git fetch origin "$GHOSTTY_COMMIT" 2>/dev/null || run_git fetch origin
git checkout -q "$GHOSTTY_COMMIT"
echo "Ghostty at $(git rev-parse HEAD) in $GHOSTTY_SRC"
