#!/usr/bin/env bash
# tooling/apply-patches writes every file the series touches, so a build made before it
# starts over. On 2026-12-21 and 22 each gate on the PC did that for some 130 changed
# files, though docs/HANDOFF.md (trap 89) said not to. Over a series on the same pin, in a
# checkout that holds a build, it stops and names tooling/move-series; --rebuild-all goes on.
# A checkout with no build, and a branch on another pin, are applied as before.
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
printf 'out/\n' > "$src/.gitignore"
echo 'int a = 1;' > "$src/chrome/browser/work.cc"
git -C "$src" add -A
git -C "$src" commit -q -m "upstream"
git -C "$src" tag "$tag"
write_pin "$repo" "$tag" "$(git -C "$src" rev-parse HEAD)"
git -C "$src" checkout -q -b stedding-work
echo 'part 1' > "$src/chrome/browser/stedding_1.cc"
git -C "$src" add -A
git -C "$src" commit -q -m "work: part 1" -m "Why: a test." -m "Removable when: never."
capture "$WORK/export.out" "$repo/tooling/update-patches"
[ "$RC" -eq 0 ] || { fail "update-patches exited $RC: $(tail -1 "$WORK/export.out")"; finish; }

capture "$WORK/nobuild.out" "$repo/tooling/apply-patches"
[ "$RC" -eq 0 ] || fail "with no build it exited $RC: $(tail -1 "$WORK/nobuild.out")"

mkdir -p "$src/out/release"
echo state > "$src/out/release/.siso_fs_state"
touch -t 202601010000 "$src/chrome/browser/stedding_1.cc"
before="$(git -C "$src" rev-parse stedding-work)"
for flag in "" --force; do
  capture "$WORK/built.out" "$repo/tooling/apply-patches" ${flag:+"$flag"}
  [ "$RC" -ne 0 ] || fail "over a built tree (${flag:-no flag}) it exited 0"
  has "$WORK/built.out" 'tooling/move-series' || fail "over a built tree (${flag:-no flag}): move-series is not named"
  [ "$(git -C "$src" rev-parse stedding-work)" = "$before" ] || fail "over a built tree (${flag:-no flag}) the branch moved"
  [ -n "$(find "$src/chrome/browser/stedding_1.cc" ! -newermt '2026-01-02')" ] ||
    fail "over a built tree (${flag:-no flag}) it wrote an unchanged file"
done

git -C "$src" update-index -q --refresh
capture "$WORK/all.out" "$repo/tooling/apply-patches" --rebuild-all
[ "$RC" -eq 0 ] || fail "--rebuild-all exited $RC: $(tail -1 "$WORK/all.out")"

# The next pin: the branch still stands on the old one, so the series has to be applied.
git -C "$src" checkout -q --detach "$tag"
echo 'int b = 2;' >> "$src/chrome/browser/work.cc"
git -C "$src" commit -q -a -m "upstream, later"
git -C "$src" tag 100.0.1.3
write_pin "$repo" 100.0.1.3 "$(git -C "$src" rev-parse HEAD)"
capture "$WORK/pin.out" "$repo/tooling/apply-patches"
[ "$RC" -eq 0 ] || fail "after a pin move it exited $RC: $(tail -1 "$WORK/pin.out")"
[ "$(git -C "$src" rev-list --count "100.0.1.3..stedding-work")" = 1 ] || fail "the series is not on the new pin"
finish
