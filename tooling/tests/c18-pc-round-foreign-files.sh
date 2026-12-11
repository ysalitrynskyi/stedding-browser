#!/usr/bin/env bash
# tooling/pc-round left on the PC the files of earlier rounds sent with --only, and of
# agents' own copies: it put back to HEAD only what a full sync had recorded as sent. Later
# rounds built with them, and on 2026-12-10 a .cc that reached the PC without its new .h
# failed every agent's Windows build. A sync now leaves the PC's checkout as HEAD, plus this
# round's files, plus the PC's own (tooling/apply-branding's files, chrome/VERSION,
# reclient's reproxy.*); the files it puts back are kept in a tar first, and a dry run lists
# them. Here two scratch checkouts stand in for the Mac's and the PC's, and pc-round's ssh
# steps run locally.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" pc-round lib.sh apply-branding brand/product_name.py
write_pin "$repo" 1.0.0.1
# tooling/pc-round less its last line, `main "$@"`: its functions without a command.
sed '$d' "$repo/tooling/pc-round" >"$repo/tooling/pc-round-lib.sh"

# One commit, two working trees.
mac="$WORK/mac"
pc="$WORK/pc"
make_repo "$mac"
for f in chrome/a.cc chrome/b.cc chrome/VERSION chrome/app/theme/chromium/BRANDING \
  chrome/app/chromium_strings.grd chrome/app/resources/chromium_strings_fr.xtb \
  components/c.cc; do
  mkdir -p "$mac/$(dirname "$f")"
  echo "head $f" >"$mac/$f"
done
mkdir -p "$mac/chrome/app/theme/chromium/mac/AppIcon.icon"
echo head >"$mac/chrome/app/theme/chromium/mac/AppIcon.icon/icon.json"
git -C "$mac" add -A
git -C "$mac" commit -q -m checkout
git clone -q "$mac" "$pc"

# The PC: another agent's leftovers, and its own changes.
echo "foreign a" >"$pc/chrome/a.cc"
echo "foreign header" >"$pc/chrome/foreign.h"
rm "$pc/components/c.cc"
echo "pc version" >"$pc/chrome/VERSION"
echo "pc branding" >"$pc/chrome/app/theme/chromium/BRANDING"
echo "pc strings" >"$pc/chrome/app/chromium_strings.grd"
echo "pc fr" >"$pc/chrome/app/resources/chromium_strings_fr.xtb"
mkdir -p "$pc/chrome/app/theme/chromium/mac/AppIcon.icon/Assets"
echo layer >"$pc/chrome/app/theme/chromium/mac/AppIcon.icon/Assets/arch.svg"
# The Mac: this round's files, and work in progress the round leaves out.
echo "mine b" >"$mac/chrome/b.cc"
echo "mine header" >"$mac/chrome/mine.h"
echo "someone's a" >"$mac/chrome/a.cc"

pctmp="$WORK/pc-temp"
mkdir -p "$pctmp"
# What the full syncs before recorded as sent: nothing of the files above.
: >"$pctmp/sent.txt"

# Runs sync_files with --only and the dry-run flag given, its ssh steps local.
run_sync() {
  # shellcheck disable=SC2016  # expanded by the inner shell
  capture "$WORK/sync.out" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
    CHROMIUM_SRC="$2"
    pc_put() { cp "$2" "$PCTMP/${3#stedding-pc-round/}"; }
    pc_ps() { :; }
    pc_bash() { printf "%s\n" "$2" | sed "s|/tmp/stedding-pc-round|$PCTMP|g" | bash; }
    only="chrome/b.cc chrome/mine.h"
    work="$(mktemp -d)"
    sync_files host "$3" "$work" "$4"' _ "$repo/tooling" "$mac" "$pc" "$1"
}
export PCTMP="$pctmp"

run_sync 1
[ "$RC" -eq 0 ] || fail "the dry run exited $RC: $(tail -3 "$WORK/sync.out")"
for f in chrome/a.cc chrome/foreign.h components/c.cc; do
  has "$WORK/sync.out" "reset +$f\$" || fail "the dry run does not list $f as going back to HEAD"
done
for f in chrome/VERSION chrome/app/theme/chromium/BRANDING chrome/app/chromium_strings.grd \
  chrome/app/resources/chromium_strings_fr.xtb chrome/app/theme/chromium/mac/AppIcon.icon/Assets/arch.svg; do
  has "$WORK/sync.out" "reset +$f\$" && fail "the dry run would put back the PC's own $f"
done
[ "$(cat "$pc/chrome/a.cc")" = "foreign a" ] || fail "the dry run changed the PC's files"

run_sync 0
[ "$RC" -eq 0 ] || fail "the sync exited $RC: $(tail -5 "$WORK/sync.out")"
[ "$(cat "$pc/chrome/a.cc")" = "head chrome/a.cc" ] ||
  fail "a file another round left on the PC is still there: $(cat "$pc/chrome/a.cc")"
[ ! -e "$pc/chrome/foreign.h" ] || fail "a new file another round left on the PC is still there"
[ -f "$pc/components/c.cc" ] || fail "a file deleted on the PC is not back"
[ "$(cat "$pc/chrome/b.cc")" = "mine b" ] || fail "this round's file did not reach the PC"
[ "$(cat "$pc/chrome/mine.h")" = "mine header" ] || fail "this round's new file did not reach the PC"
[ "$(cat "$pc/chrome/VERSION")" = "pc version" ] || fail "the PC's chrome/VERSION was put back"
[ "$(cat "$pc/chrome/app/theme/chromium/BRANDING")" = "pc branding" ] || fail "the PC's branding was put back"
[ "$(cat "$pc/chrome/app/chromium_strings.grd")" = "pc strings" ] || fail "the PC's product name was put back"
[ "$(cat "$pc/chrome/app/resources/chromium_strings_fr.xtb")" = "pc fr" ] ||
  fail "the PC's translated product name was put back"
[ -f "$pc/chrome/app/theme/chromium/mac/AppIcon.icon/Assets/arch.svg" ] ||
  fail "a file of the PC's branding bundle was deleted"
kept="$(find "$pctmp" -name 'foreign-*.tar' | head -1)"
if [ -z "$kept" ]; then
  fail "the files put back were not kept in a foreign-<time>.tar"
else
  tar -tf "$kept" >"$WORK/kept.txt"
  has "$WORK/kept.txt" '^chrome/a\.cc$' || fail "the tar does not hold chrome/a.cc: $(tr '\n' ' ' <"$WORK/kept.txt")"
  has "$WORK/kept.txt" '^chrome/foreign\.h$' || fail "the tar does not hold chrome/foreign.h"
fi
finish
