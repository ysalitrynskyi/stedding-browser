#!/usr/bin/env bash
# tooling/repair-checkout finds the git metadata that names a git cache the checkout no
# longer uses, after a move. It looked only for a '.git-cache' path, the layout before
# trap 146; the cache has lived beside the checkout as <root>-git-cache since, so it found
# nothing stale, said so and passed (BACKLOG S-579, the 2026-11-22 review's unread chunk
# T07). Both layouts are found and rewritten.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh repair-checkout
write_pin "$repo" 150.0.1.1
export CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
mkdir -p "$src/.git" "$src/third_party/beside/.git/objects/info" \
  "$src/third_party/inside/.git/objects/info"
# Moved from /old/place: one dependency from the cache beside the checkout, one from the
# cache inside it, as gclient wrote them.
echo "/old/place/chromium-git-cache/chromium.googlesource.com-beside/objects" \
  > "$src/third_party/beside/.git/objects/info/alternates"
echo "/old/place/chromium/.git-cache/chromium.googlesource.com-inside/objects" \
  > "$src/third_party/inside/.git/objects/info/alternates"

capture "$WORK/check.out" "$repo/tooling/repair-checkout" --check
[ "$RC" -ne 0 ] || fail "--check passed a checkout whose metadata names /old/place's cache"
has "$WORK/check.out" '2 file\(s\) reference a git cache other than' ||
  fail "--check did not find both stale files: $(grep -a -m1 -E 'stale|reference' "$WORK/check.out")"

capture "$WORK/repair.out" "$repo/tooling/repair-checkout"
[ "$RC" -eq 0 ] || fail "repair-checkout exited $RC: $(tail -1 "$WORK/repair.out")"
for dep in beside inside; do
  got="$(cat "$src/third_party/$dep/.git/objects/info/alternates")"
  [ "$got" = "$WORK/chromium-git-cache/chromium.googlesource.com-$dep/objects" ] ||
    fail "$dep's alternates after the repair: $got"
done
capture "$WORK/again.out" "$repo/tooling/repair-checkout" --check
[ "$RC" -eq 0 ] || fail "--check after the repair exited $RC"
finish
