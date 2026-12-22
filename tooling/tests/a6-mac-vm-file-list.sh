#!/usr/bin/env bash
# tooling/mac-vm/vm.sh copies a build's browser tests into the guest from the build's own list.
# That list names folders and the files inside them, tools that only upload results (1.3 GB),
# and files a build did not make: each entry must be sent once, and none of the last two. It
# leaves out the pages the tests load, and they must go too. A stand-in ssh takes the stream;
# a stand-in tart says whether the guest runs.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh mac-vm/vm.sh || finish
write_pin "$repo" 150.0.1.1

src="$WORK/src"; out="$src/out/release"
mkdir -p "$out/gen/a" "$out/Stedding.app/Contents" "$src/tools/skia_goldctl/mac" "$src/net/data" "$src/chrome/test/data"
for f in "$out/stedding_browser_tests" "$out/gen/a/one" "$out/Stedding.app/Contents/Info.plist" \
         "$src/tools/skia_goldctl/mac/goldctl" "$src/net/data/cert" "$src/chrome/test/data/title1.html"; do echo x > "$f"; done
printf '%s\n' ./stedding_browser_tests ./gen/a/one gen/ Stedding.app/ Stedding.app/Contents/Info.plist \
  ../../tools/skia_goldctl/mac/goldctl ../../net/data/cert ./never_built > "$out/stedding_browser_tests.runtime_deps"

vm="$WORK/vm"; mkdir -p "$vm/tool/tart.app/Contents/MacOS" "$WORK/bin" "$WORK/guest"
cat > "$vm/tool/tart.app/Contents/MacOS/tart" <<SH
#!/usr/bin/env bash
case "\$1" in
  list) echo '[{"Name":"other","State":"stopped"},{"Name":"stedding","State":"running"}]' ;;
  *) echo "\$*" >> "$WORK/tart-calls" ;;
esac
SH
cat > "$WORK/bin/ssh" <<SH
#!/usr/bin/env bash
case "\${!#}" in tar*) tar -xf - -C "$WORK/guest" ;; esac
SH
chmod +x "$vm/tool/tart.app/Contents/MacOS/tart" "$WORK/bin/ssh"
export STEDDING_VM_DIR="$vm" CHROMIUM_SRC="$src" PATH="$WORK/bin:$PATH"

capture "$WORK/out" "$repo/tooling/mac-vm/vm.sh" tests
[ "$RC" -eq 0 ] || fail "tests: exit $RC: $(tail -2 "$WORK/out")"
want="$(printf '%s\n' chrome/test/data net/data out/release/Stedding.app out/release/gen out/release/stedding_browser_tests)"
[ "$(cat "$vm/tests.list")" = "$want" ] || fail "the list is: $(tr '\n' ' ' < "$vm/tests.list")"
[ -f "$WORK/guest/out/release/gen/a/one" ] || fail "a file inside a listed folder did not arrive"
[ -f "$WORK/guest/chrome/test/data/title1.html" ] || fail "the tests' pages did not arrive"
[ ! -e "$WORK/guest/tools" ] || fail "a tool that only uploads results was sent"

capture "$WORK/out" "$repo/tooling/mac-vm/vm.sh" status
[ "$(cat "$WORK/out")" = running ] || fail "status says $(cat "$WORK/out")"
capture "$WORK/out" env STEDDING_VM_NAME=other "$repo/tooling/mac-vm/vm.sh" stop
[ ! -e "$WORK/tart-calls" ] || fail "stop called tart for a guest that is off: $(cat "$WORK/tart-calls")"
capture "$WORK/out" "$repo/tooling/mac-vm/vm.sh" stop
grep -qx 'stop stedding' "$WORK/tart-calls" || fail "stop did not stop the running guest"
capture "$WORK/out" "$repo/tooling/mac-vm/vm.sh" nonsense
[ "$RC" -eq 2 ] || fail "an unknown command exits $RC, not 2"
finish
