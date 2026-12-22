#!/usr/bin/env bash
# tooling/fold-fix with STEDDING_FOLD_UNTIL (BACKLOG S-580): code a patch uses before the
# patch that adds what it needs is taken out of that patch and the ones after it, up to
# the owner, which keeps it, as do the commits after the owner; a later change to the same
# file in between keeps its own lines. The tip's tree, the index and the working tree
# stay as they were, and the owner's message can say what it now brings
# (STEDDING_FOLD_UNTIL_MESSAGE). Without it, a fold always ran to the tip, and a change
# read against the tip could not take out code the tip has in another form.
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
commit() { git -C "$src" add -A && git -C "$src" commit -q -m "$1" && git -C "$src" rev-parse HEAD; }
printf '%s\n' one two three four five six seven eight nine > "$src/a.txt"
start="$(commit "start a")"
# The early patch uses what the owner brings (the "uses owner" line).
awk '{ print } /^three$/ { print "uses owner" }' "$src/a.txt" > "$WORK/t" && mv "$WORK/t" "$src/a.txt"
early="$(commit "early")"
sed 's/^eight$/eight (between)/' "$src/a.txt" > "$WORK/t" && mv "$WORK/t" "$src/a.txt"
commit "between" >/dev/null
echo owner > "$src/b.txt"
owner="$(commit "owner")"
# After the owner, the line the early patch added changes.
sed 's/^uses owner$/uses owner, later/' "$src/a.txt" > "$WORK/t" && mv "$WORK/t" "$src/a.txt"
commit "later" >/dev/null
old_tip_tree="$(git -C "$src" rev-parse 'HEAD^{tree}')"
tip_count="$(git -C "$src" rev-list --count HEAD)"
# Someone else's change in the working tree, unfolded.
echo theirs >> "$src/b.txt"

mkdir -p "$WORK/fix"
git -C "$src" show "$early:a.txt" | grep -vx 'uses owner' > "$WORK/fix/a.txt"
printf 'owner, and the line that uses it\n' > "$WORK/owner-message"
capture "$WORK/out" env STEDDING_FOLD_UNTIL="$owner" STEDDING_FOLD_FROM="$WORK/fix" \
  STEDDING_FOLD_UNTIL_MESSAGE="$WORK/owner-message" "$repo/tooling/fold-fix" "$early" a.txt
[ "$RC" -eq 0 ] || fail "the fold did not run: $(tail -2 "$WORK/out")"
[ "$(git -C "$src" rev-parse 'HEAD^{tree}')" = "$old_tip_tree" ] || fail "the tip's tree changed"
[ "$(git -C "$src" rev-list --count HEAD)" -eq "$tip_count" ] || fail "the number of commits changed"
git -C "$src" show HEAD~3:a.txt | matches -x 'uses owner' && fail "the early commit still uses the owner's code"
git -C "$src" show HEAD~2:a.txt | matches -x 'uses owner' && fail "the commit between still uses the owner's code"
git -C "$src" show HEAD~2:a.txt | matches -x 'eight (between)' || fail "the commit between lost its own change"
git -C "$src" show HEAD~1:a.txt | matches -x 'uses owner' || fail "the owner does not have the code"
[ "$(git -C "$src" rev-parse 'HEAD~1^{tree}')" = "$(git -C "$src" rev-parse "$owner^{tree}")" ] ||
  fail "the owner's tree changed"
[ "$(git -C "$src" log -1 --format=%s HEAD~1)" = "owner, and the line that uses it" ] ||
  fail "the owner's message is not the one given"
[ "$(git -C "$src" log -1 --format=%s HEAD~3)" = "early" ] || fail "the early commit's message changed"
[ "$(git -C "$src" diff --cached --name-only)" = "" ] || fail "the index does not match the new tip"
tail -1 "$src/b.txt" | grep -qx theirs || fail "the working tree lost a change"
[ "$(git -C "$src" rev-parse HEAD~4)" = "$start" ] || fail "a commit before the early one was rewritten"

# An owner that is not after the commit named is refused, and nothing moves.
tip="$(git -C "$src" rev-parse HEAD)"
capture "$WORK/out2" env STEDDING_FOLD_UNTIL="$(git -C "$src" rev-parse HEAD~3)" \
  STEDDING_FOLD_FROM="$WORK/fix" "$repo/tooling/fold-fix" "$(git -C "$src" rev-parse HEAD~2)" a.txt
[ "$RC" -ne 0 ] || fail "an owner before the commit named was taken"
[ "$(git -C "$src" rev-parse HEAD)" = "$tip" ] || fail "a refused fold moved the branch"
finish
