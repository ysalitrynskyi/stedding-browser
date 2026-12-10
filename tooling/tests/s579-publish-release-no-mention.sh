#!/usr/bin/env bash
# tooling/publish-release goes through its whole report when the notes are right. Its
# check for a bare @mention ran grep in a pipeline that set -e and pipefail end the
# script on: with no mention, the only notes it lets through, grep found nothing, and
# every --check and every publish stopped after the "notes" line with status 1 and no
# message (BACKLOG S-579, the 2026-11-22 review's unread chunk T05).
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh publish-release
write_pin "$repo" 150.0.1.1
printf '0.9.1\n' > "$repo/VERSION"
mkdir -p "$repo/docs/release-notes"
# Typed text in backticks, as the notes are meant to hold it, and no bare @mention.
# shellcheck disable=SC2016 # the backticks are literal
printf '# Stedding 0.9.1\n\nOn Chromium 150.0.1.1. Type `@Work rust` in the command bar.\n' \
  > "$repo/docs/release-notes/v0.9.1.md"
git -C "$repo" remote add origin https://github.com/test/stedding
git -C "$repo" add -A
git -C "$repo" commit -q -m "0.9.1"
stub gh <<'GH'
case "$1 $2" in
  "auth status") exit 0 ;;
  "repo view") echo WRITE; exit 0 ;;
  "api repos/test/stedding/releases/latest") echo '{"tag_name":"v0.9.0"}'; exit 0 ;;
esac
exit 1
GH

capture "$WORK/clean.out" "$repo/tooling/publish-release" --check
has "$WORK/clean.out" '^  chromium ' ||
  fail "the report stopped before the Chromium line: $(tail -2 "$WORK/clean.out" | tr '\n' ' ')"
has "$WORK/clean.out" 'ready to |not ready' ||
  fail "the report never said whether the release is ready: $(tail -2 "$WORK/clean.out" | tr '\n' ' ')"
has "$WORK/clean.out" 'bare @mention' &&
  fail "a mention in backticks was read as a bare one"

# A bare mention is still refused.
printf '# Stedding 0.9.1\n\nOn Chromium 150.0.1.1. Thanks @someone.\n' \
  > "$repo/docs/release-notes/v0.9.1.md"
git -C "$repo" commit -q -am "a bare mention"
capture "$WORK/bare.out" "$repo/tooling/publish-release" --check
has "$WORK/bare.out" 'bare @mention' || fail "a bare @mention was not refused"
finish
