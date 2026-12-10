#!/usr/bin/env bash
# .github/workflows/checks.yml's Seen red job reads only the commits of its own push
# (github.event.before..github.sha). The workflow cancelled a run in progress when the next
# push came, so a cancelled push's commits were never read by it. Only a pull request's
# runs are cancelled now. Read from the workflow beside the tooling under test.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

workflow="$TOOLING/../.github/workflows/checks.yml"
[ -f "$workflow" ] || { fail "no workflow at $workflow"; finish; }
setting="$(awk '/^concurrency:/ { on = 1; next } on && /^[^ ]/ { on = 0 } on && /cancel-in-progress:/ { sub(/.*cancel-in-progress: */, ""); print }' "$workflow")"
case "$setting" in
  "\${{ github.event_name == 'pull_request' }}") ;;
  *) fail "checks.yml cancels runs with: ${setting:-nothing}; a push's run must not be cancelled" ;;
esac
has "$workflow" 'github\.event\.before' || fail "the Seen red job no longer reads github.event.before; look at this test again"

finish
