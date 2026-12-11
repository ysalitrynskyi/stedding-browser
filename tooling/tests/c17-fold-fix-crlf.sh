#!/usr/bin/env bash
# tooling/fold-fix hashed its merged files by their temporary path, so Git chose their
# filters by that path: with core.autocrlf=input, a file with CRLF line ends that
# .gitattributes marks -text (the elevation service's MIDL outputs) was folded with LF
# ends, and the tree-identity check failed after the whole rewrite. Each blob is now hashed
# as the file it stands for (`--path`), so its own attributes apply.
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
git -C "$src" config core.autocrlf input
git -C "$src" checkout -q -b work
echo 'gen.h -text' > "$src/.gitattributes"
printf 'one\r\ntwo\r\nthree\r\nfour\r\nfive\r\n' > "$src/gen.h"
git -C "$src" add .gitattributes gen.h && git -C "$src" commit -q -m "add gen"
target="$(git -C "$src" rev-parse HEAD)"
# A later commit changes the file too, so the fix is merged into it, not taken whole.
printf 'one\r\ntwo\r\nthree\r\nfour\r\nfive (later)\r\n' > "$src/gen.h"
git -C "$src" add gen.h && git -C "$src" commit -q -m "change gen"

printf 'one (fixed)\r\ntwo\r\nthree\r\nfour\r\nfive (later)\r\n' > "$src/gen.h"
capture "$WORK/out" "$repo/tooling/fold-fix" "$target" gen.h
[ "$RC" -eq 0 ] || fail "the fold did not run: $(tail -2 "$WORK/out")"
git -C "$src" show HEAD:gen.h | cmp -s - "$src/gen.h" ||
  fail "the tip's gen.h is not the working tree's: its line ends changed"
git -C "$src" show HEAD~1:gen.h | grep -q $'^one (fixed)\r$' ||
  fail "the commit named did not keep the CRLF ends"
finish
