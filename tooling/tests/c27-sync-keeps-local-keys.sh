#!/usr/bin/env bash
# tooling/sync-chromium records CHROMIUM_ROOT in .stedding-local and leaves the file's other
# keys alone: the Windows PC's (STEDDING_PC_*) are kept there too, and on 2026-12-16 a pin
# move lost them.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh
write_pin "$repo" 150.0.1.1
mkdir -p "$WORK/elsewhere" "$HOME/chromium"
remember() {
  # shellcheck disable=SC2016  # expanded by the bash that sources lib.sh
  CHROMIUM_ROOT="$1" "$TEST_BASH" -c '. "$1/tooling/lib.sh"; remember_chromium_root' _ "$repo" > "$WORK/out" 2>&1 ||
    fail "remember_chromium_root failed: $(tail -1 "$WORK/out")"
}
local_file="$repo/.stedding-local"
printf '%s\n' 'CHROMIUM_ROOT=/old' '# The PC.' 'STEDDING_PC_HOST=pc' 'STEDDING_PC_SRC=C:\chromium\src' > "$local_file"

remember "$WORK/elsewhere"
remember "$WORK/elsewhere"
[ "$(grep -c '^CHROMIUM_ROOT=' "$local_file")" = 1 ] || fail "CHROMIUM_ROOT is there more than once"
has "$local_file" "^CHROMIUM_ROOT=$WORK/elsewhere\$" || fail "the new CHROMIUM_ROOT was not recorded"
has "$local_file" '^STEDDING_PC_HOST=pc$' || fail "a sync lost STEDDING_PC_HOST"
grep -qxF 'STEDDING_PC_SRC=C:\chromium\src' "$local_file" || fail "a sync lost or changed STEDDING_PC_SRC"
[ "$(grep -c 'Written by' "$local_file")" = 1 ] || fail "the heading is repeated"

# The default place needs no record; the other keys stay.
remember "$HOME/chromium"
has "$local_file" '^CHROMIUM_ROOT=' && fail "the default place was recorded"
has "$local_file" '^STEDDING_PC_HOST=pc$' || fail "going back to the default lost STEDDING_PC_HOST"
printf 'CHROMIUM_ROOT=/old\n' > "$local_file"
remember "$HOME/chromium"
[ ! -e "$local_file" ] || fail "a file naming only CHROMIUM_ROOT stayed for the default place"
finish
