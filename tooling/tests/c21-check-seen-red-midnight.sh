#!/usr/bin/env bash
# tooling/check-seen-red gave git the rule's first day as a date alone, which git reads as
# that day at the current time of day: every commit made earlier that day was skipped, and
# a commit made at 00:36 with a new test and no footer passed as "ok: 0 commit(s)" later the
# same day (2026-12-11). The rule now starts at an instant, so a commit made just after it
# is held to the rule, and one made just before it is not, whatever the time of the run.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" check-seen-red || finish
mkdir -p "$repo/tooling/tests"
base="$(git -C "$repo" rev-parse HEAD)"
commit_at() { # commit_at DATE MESSAGE: the tree as it is, committed at DATE
  git -C "$repo" add -A
  GIT_COMMITTER_DATE="$1" GIT_AUTHOR_DATE="$1" git -C "$repo" commit -q -m "$2"
}

# Half a minute before the rule starts, and half a minute after: neither has a footer.
printf 'echo\n' > "$repo/tooling/tests/s998-before.sh"
commit_at 2026-12-11T04:59:30+0000 "a test from just before the rule"
printf 'echo\n' > "$repo/tooling/tests/s999-after.sh"
commit_at 2026-12-11T05:00:30+0000 "a test from just after the rule began"

capture "$WORK/check.out" bash -c "cd '$repo' && python3 tooling/check-seen-red '$base..HEAD'"
[ "$RC" -eq 1 ] || fail "a commit just after the rule began passed (exit $RC): $(head -2 "$WORK/check.out")"
has "$WORK/check.out" 's999-after is new' || fail "the test from just after the rule began is not reported"
has "$WORK/check.out" 's998-before' && fail "the test from before the rule is reported"
finish
