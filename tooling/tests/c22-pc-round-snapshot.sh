#!/usr/bin/env bash
# A PC round's sync read the Mac's shared checkout, its HEAD and working tree, so it ran
# under the checkout's lock, and a Mac build holding that lock with a break in the tree kept
# a PC round idle for 19 minutes (2026-12-11). `tooling/pc-round --snapshot-make DIR` takes
# what the sync needs in one short step: the base commit, the files and a manifest. A later
# `--sync-only --snapshot DIR` sends exactly that and moves the PC's series to that base
# from the Mac's git objects, whatever HEAD and the working tree hold by then. A snapshot
# whose base is no longer in a branch of the Mac's checkout (a fold rewrote it) is refused.
# Here two scratch checkouts stand in for the Mac's and the PC's, and pc-round's ssh steps
# run locally.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" pc-round lib.sh apply-branding brand/product_name.py || finish
# tooling/pc-round less its last line, `main "$@"`: its functions without a command.
sed '$d' "$repo/tooling/pc-round" > "$repo/tooling/pc-round-lib.sh"

# The Mac's checkout: the pin, then the series' first commit. The PC is at the pin.
mac="$WORK/mac"
pc="$WORK/pc"
make_repo "$mac"
mkdir -p "$mac/chrome"
for f in a b c; do echo "pin $f" > "$mac/chrome/$f.cc"; done
git -C "$mac" add -A && git -C "$mac" commit -q -m pin
pin="$(git -C "$mac" rev-parse HEAD)"
write_pin "$repo" 1.0.0.1 "$pin"
git clone -q "$mac" "$pc"
echo "series c" > "$mac/chrome/c.cc"
git -C "$mac" commit -q -am "the series"
base="$(git -C "$mac" rev-parse HEAD)"
# This round's files, and someone else's work in progress the round leaves out.
echo "snap b" > "$mac/chrome/b.cc"
echo "snap h" > "$mac/chrome/new.h"
echo "someone's a" > "$mac/chrome/a.cc"

pctmp="$WORK/pc-temp"
mkdir -p "$pctmp"
export PCTMP="$pctmp" MAC="$mac" PC="$pc"
# Runs main with the PC's steps local; no PC is named for --snapshot-make, which needs none.
run_main() {
  # shellcheck disable=SC2016  # expanded by the inner shell
  capture "$WORK/main.out" "$TEST_BASH" -c 'cd "$1" && shift && . ./pc-round-lib.sh &&
    CHROMIUM_SRC="$MAC"
    local_key() { [ -n "${STAND_IN_NO_PC:-}" ] || echo x; }
    posix_of() { printf "%s" "$PC"; }
    pc_put() { cp "$2" "$PCTMP/${3#stedding-pc-round/}"; }
    pc_ps() { :; }
    pc_bash() { printf "%s\n" "$2" | sed "s|/tmp/stedding-pc-round|$PCTMP|g" | bash; }
    main "$@"' _ "$repo/tooling" "$@"
}

# 1. The snapshot, with no PC named: the base, this round's files and their manifest.
snap="$WORK/snap"
STAND_IN_NO_PC=1 run_main --snapshot-make "$snap" --only "chrome/b.cc chrome/new.h"
[ "$RC" -eq 0 ] || fail "--snapshot-make exited $RC: $(tail -3 "$WORK/main.out")"
[ "$(cat "$snap/base" 2>/dev/null)" = "$base" ] || fail "the snapshot does not hold the checkout's HEAD as its base"
has "$snap/manifest.tsv" '^chrome/b\.cc	' || fail "the manifest does not list chrome/b.cc"
has "$snap/manifest.tsv" '^chrome/new\.h	' || fail "the manifest does not list the new chrome/new.h"
has "$snap/manifest.tsv" '^chrome/a\.cc' && fail "the manifest lists a file outside --only"

# 2. The Mac moves on: a new commit, and this round's file changed again.
echo "later c" > "$mac/chrome/c.cc"
git -C "$mac" commit -q -m "a later commit" -- chrome/c.cc
echo "later b" > "$mac/chrome/b.cc"

# 3. The sync sends the snapshot and moves the PC to its base, not to today's HEAD.
run_main --sync-only --snapshot "$snap"
[ "$RC" -eq 0 ] || fail "--sync-only --snapshot exited $RC: $(tail -4 "$WORK/main.out")"
[ "$(git -C "$pc" rev-parse HEAD)" = "$base" ] || fail "the PC is not at the snapshot's base: $(git -C "$pc" log --oneline -1)"
[ "$(cat "$pc/chrome/b.cc")" = "snap b" ] || fail "the PC does not have the snapshot's chrome/b.cc: $(cat "$pc/chrome/b.cc")"
[ "$(cat "$pc/chrome/new.h" 2>/dev/null)" = "snap h" ] || fail "the PC does not have the snapshot's new chrome/new.h"
[ "$(cat "$pc/chrome/c.cc")" = "series c" ] || fail "the PC's chrome/c.cc is not the base's: $(cat "$pc/chrome/c.cc")"
[ "$(cat "$pc/chrome/a.cc")" = "pin a" ] || fail "a file outside the snapshot reached the PC"

# 4. A fold rewrites the series: the snapshot's base is in no branch now, and is refused.
git -C "$mac" reset -q --hard "$pin"
echo "folded c" > "$mac/chrome/c.cc"
git -C "$mac" commit -q -am "the series, folded"
git -C "$pc" reset -q --hard "$pin"
run_main --sync-only --snapshot "$snap"
[ "$RC" -ne 0 ] || fail "a snapshot whose base a fold rewrote was sent"
has "$WORK/main.out" 'snapshot' || fail "the refusal does not say why: $(tail -2 "$WORK/main.out")"
[ "$(git -C "$pc" rev-parse HEAD)" = "$pin" ] || fail "the PC moved on a refused snapshot"
[ "$(cat "$pc/chrome/b.cc")" = "pin b" ] || fail "files were sent on a refused snapshot"
finish
