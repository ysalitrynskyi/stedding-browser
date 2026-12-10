#!/usr/bin/env bash
# When a patch does not apply, tooling/apply-patches stops with the branch holding the
# patches before it. The next run took that partial branch for unexported work and said
# to export it first, and tooling/update-patches exported it: every patch from the one
# that failed on was deleted from patches/ (BACKLOG S-579, the 2026-11-22 review's unread
# chunk T01). A partial branch is re-applied over without --force, and update-patches
# refuses to export it while it holds fewer commits than patches/ has patches.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

tag=100.0.1.2
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh apply-patches update-patches
export DEPOT_TOOLS_DIR="$WORK/depot_tools" CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
mkdir -p "$DEPOT_TOOLS_DIR" "$repo/patches"
make_repo "$src"
mkdir -p "$src/chrome/browser"
printf 'int a = 1;\nint b = 2;\n' > "$src/chrome/browser/work.cc"
git -C "$src" add -A
git -C "$src" commit -q -m "upstream"
git -C "$src" tag "$tag"
write_pin "$repo" "$tag" "$(git -C "$src" rev-parse HEAD)"
git -C "$src" checkout -q -b stedding-work
for n in 1 2 3; do
  echo "part $n" > "$src/chrome/browser/stedding_$n.cc"
  git -C "$src" add -A
  git -C "$src" commit -q -m "work: part $n" -m "Why: a test." -m "Removable when: never."
done
capture "$WORK/export.out" "$repo/tooling/update-patches"
[ "$RC" -eq 0 ] || { fail "update-patches exited $RC: $(tail -1 "$WORK/export.out")"; finish; }
second="$(find "$repo/patches" -name '0002-*.patch' | head -1)"
cp "$second" "$WORK/second.good"
# Patch 2 made to modify a file the base does not have: it cannot apply.
sed -e 's#^--- /dev/null#--- a/chrome/browser/stedding_2.cc#' -e 's#^new file mode 100644##' \
    -e 's#^@@ -0,0 +1 @@#@@ -1 +1 @@\n-part two#' "$WORK/second.good" > "$second"

capture "$WORK/broken.out" "$repo/tooling/apply-patches"
[ "$RC" -ne 0 ] || fail "apply-patches applied a patch that cannot apply"
[ "$(git -C "$src" rev-list --count "$tag..stedding-work")" = 1 ] ||
  fail "the branch does not hold the one patch before the broken one"

capture "$WORK/export2.out" "$repo/tooling/update-patches"
[ "$RC" -ne 0 ] || fail "update-patches exported a partial branch"
[ "$(find "$repo/patches" -name '000[23]-*.patch' | wc -l | tr -d ' ')" = 2 ] ||
  fail "update-patches deleted patches the partial branch does not hold: $(ls "$repo/patches")"

cp "$WORK/second.good" "$second"
capture "$WORK/again.out" "$repo/tooling/apply-patches"
[ "$RC" -eq 0 ] || fail "apply-patches over its own partial branch exited $RC: $(grep -a -m1 -E 'not where|destroyed' "$WORK/again.out")"
[ "$(git -C "$src" rev-list --count "$tag..stedding-work")" = 3 ] ||
  fail "the series is not whole after the fixed patch: $(git -C "$src" rev-list --count "$tag..stedding-work") commits"

# Whole again: update-patches exports it.
capture "$WORK/export3.out" "$repo/tooling/update-patches"
[ "$RC" -eq 0 ] || fail "update-patches of the whole series exited $RC: $(tail -1 "$WORK/export3.out")"
finish
