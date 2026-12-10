#!/usr/bin/env bash
# tooling/pc-round sent the PC only the files that differ under its list of directories, and
# third_party/win_build_output was not on it: a midl() target's BUILD.gn reached the PC
# without the checked-in MIDL outputs that go with it, and the PC's MIDL check failed every
# build (BACKLOG S-169). Here pc-round's list of changed files runs on a scratch checkout
# with a BUILD.gn and its MIDL output both changed, and an output added.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" pc-round lib.sh
write_pin "$repo" 1.0.0.1
# tooling/pc-round less its last line, `main "$@"`: its functions without a command.
sed '$d' "$repo/tooling/pc-round" >"$repo/tooling/pc-round-lib.sh"

src="$WORK/src"
make_repo "$src"
gn=chrome/elevation_service/BUILD.gn
out=third_party/win_build_output/midl/chrome/elevation_service/x64
mkdir -p "$src/$(dirname "$gn")" "$src/$out"
echo 'midl("elevation_service_idl") {}' >"$src/$gn"
printf '/* Compiler settings for ../../chrome/elevation_service/elevation_service_idl.idl:\r\n' \
  >"$src/$out/elevation_service_idl.h"
git -C "$src" add -A
git -C "$src" commit -q -m "a checkout"
echo 'midl("elevation_service_idl") { dynamic_guids = "a=b" }' >"$src/$gn"
printf '/* Compiler settings for gen/chrome/elevation_service/elevation_service_idl.idl:\r\n' \
  >"$src/$out/elevation_service_idl.h"
echo new >"$src/$out/elevation_service_idl_i.c"

# shellcheck disable=SC2016  # expanded by the inner shell
capture "$WORK/changed.out" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
  bash -c "$(list_changed_cmd "'"'"'$2'"'"'")"' _ "$repo/tooling" "$src"
[ "$RC" -eq 0 ] || fail "the list of changed files exited $RC: $(tail -3 "$WORK/changed.out")"
has "$WORK/changed.out" "^$gn"$'\t' || fail "the changed BUILD.gn is not listed: $(cat "$WORK/changed.out")"
has "$WORK/changed.out" "^$out/elevation_service_idl\\.h"$'\t' ||
  fail "the changed MIDL output is not listed, so it would not reach the PC: $(tr '\n' ' ' <"$WORK/changed.out")"
has "$WORK/changed.out" "^$out/elevation_service_idl_i\\.c"$'\t' ||
  fail "the added MIDL output is not listed: $(tr '\n' ' ' <"$WORK/changed.out")"
finish
