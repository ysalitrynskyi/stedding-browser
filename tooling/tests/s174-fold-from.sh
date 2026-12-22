#!/usr/bin/env bash
# tooling/fold-fix with STEDDING_FOLD_FROM: when someone else is changing the same file in
# the shared working tree, only the change in the folder is folded, into the commit named
# and the ones after it; the other change stays in the working tree, unfolded, and the
# index matches the new tip. Without it, a fold took the working tree's file whole.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh fold-fix || finish
write_pin "$repo" 150.0.1.1
export CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
make_repo "$src"
git -C "$src" checkout -q -b work
printf '%s\n' one two three four five six seven eight nine > "$src/a.txt"
git -C "$src" add a.txt && git -C "$src" commit -q -m "add a"
target="$(git -C "$src" rev-parse HEAD)"
echo later > "$src/b.txt"
git -C "$src" add b.txt && git -C "$src" commit -q -m "add b"
tip_count="$(git -C "$src" rev-list --count HEAD)"

# Theirs on line 2, mine on line 8; the folder holds HEAD's file with mine alone.
sed 's/^two$/two (theirs)/; s/^eight$/eight (mine)/' "$src/a.txt" > "$WORK/both.txt"
cp "$WORK/both.txt" "$src/a.txt"
mkdir -p "$WORK/mine"
git -C "$src" show HEAD:a.txt | sed 's/^eight$/eight (mine)/' > "$WORK/mine/a.txt"

capture "$WORK/out" env STEDDING_FOLD_FROM="$WORK/mine" "$repo/tooling/fold-fix" "$target" a.txt
[ "$RC" -eq 0 ] || fail "the fold did not run: $(tail -2 "$WORK/out")"
git -C "$src" show HEAD:a.txt | cmp -s - "$WORK/mine/a.txt" ||
  fail "the tip's a.txt is not the folder's: $(git -C "$src" show HEAD:a.txt | sed -n 2p)"
git -C "$src" show HEAD~1:a.txt | matches -x 'eight (mine)' || fail "the commit named did not take the change"
[ "$(git -C "$src" rev-list --count HEAD)" -eq "$tip_count" ] || fail "the number of commits changed"
cmp -s "$src/a.txt" "$WORK/both.txt" || fail "the working tree lost a change"
[ "$(git -C "$src" diff --cached --name-only)" = "" ] || fail "the index does not match the new tip"
if ! { [ "$(git -C "$src" diff -U0 a.txt | grep -c '^[-+][^-+]')" -eq 2 ] &&
  git -C "$src" diff a.txt | matches -x '+two (theirs)'; }; then
  fail "the working tree's difference from the tip is not their change alone"
fi
finish
