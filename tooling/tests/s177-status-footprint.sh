#!/usr/bin/env bash
# tooling/status prints the series' footprint against the pin, so a document says how
# much of Chromium the series changes from a command and not from a claim (ADR 0045):
# the upstream files edited or deleted with their lines, how many are in the engine, and
# the files added. Before, it printed no footprint.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh status || finish
mkdir -p "$repo/tooling/args"
printf 'is_debug = false\n' > "$repo/tooling/args/release.gn"
printf '#!/usr/bin/env bash\n' > "$repo/tooling/dev"
chmod +x "$repo/tooling/dev"
printf '| S-1 | x |\n' > "$repo/BACKLOG.md"
mkdir -p "$repo/patches"

src="$WORK/chromium/src"
make_repo "$src"
mkdir -p "$src/content/browser" "$src/chrome/browser" "$src/net"
printf 'one\ntwo\nthree\n' > "$src/content/browser/a.cc"
printf 'one\n' > "$src/chrome/browser/b.cc"
printf 'gone\n' > "$src/net/c.cc"
git -C "$src" add -A
git -C "$src" commit -q -m pin
write_pin "$repo" 150.0.1.1 "$(git -C "$src" rev-parse HEAD)"
git -C "$src" checkout -q -b stedding-work
# The series: two lines changed in content/, one added to chrome/, a file deleted from
# net/, and a new file of four lines.
printf 'one\nTWO\nTHREE\n' > "$src/content/browser/a.cc"
printf 'one\nmore\n' > "$src/chrome/browser/b.cc"
git -C "$src" rm -q "$src/net/c.cc"
printf '1\n2\n3\n4\n' > "$src/chrome/browser/new.cc"
git -C "$src" add -A
git -C "$src" commit -q -m series
# Branding, uncommitted, is not the series.
printf 'branded\n' >> "$src/chrome/browser/b.cc"

export CHROMIUM_ROOT="$WORK/chromium"
capture "$WORK/status.out" "$repo/tooling/status"
[ "$RC" -eq 0 ] || fail "tooling/status exited $RC: $(tail -1 "$WORK/status.out")"
has "$WORK/status.out" '^series: +3 upstream files edited \(\+3 -3; engine: content 1, blink 0, net 1, v8 0\), 1 files added \(\+4\)$' ||
  fail "no footprint, or a wrong one: $(grep -E '^series' "$WORK/status.out" || echo none)"
capture "$WORK/status.md" "$repo/tooling/status" --markdown
has "$WORK/status.md" '^\| Series footprint \| 3 upstream files edited' ||
  fail "the markdown table has no footprint row"
[ -e "$src/.git/index.lock" ] && fail "tooling/status left a lock in the checkout"
finish
