#!/usr/bin/env bash
# tooling/status counts the checkout's uncommitted files, leaving out the branding
# tooling/apply-branding applies uncommitted. It kept a list of its own that drifted from
# lib.sh's BRANDING_PATHS_ERE: product_refresh.icon, which apply-branding writes, counted
# as work in progress. Every path lib.sh names as branding is left out now, and other
# files, untracked ones too, still count.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh status || finish
mkdir -p "$repo/tooling/args" "$repo/patches"
printf 'is_debug = false\n' > "$repo/tooling/args/release.gn"
printf '#!/usr/bin/env bash\n' > "$repo/tooling/dev"
chmod +x "$repo/tooling/dev"
printf '| S-1 | x |\n' > "$repo/BACKLOG.md"

src="$WORK/chromium/src"
make_repo "$src"
branded="components/vector_icons/chromium/product_refresh.icon
chrome/app/resources/chromium_strings_uk.xtb
chrome/app/theme/chromium/BRANDING
chrome/VERSION"
for path in $branded chrome/browser/work.cc; do
  mkdir -p "$src/$(dirname "$path")"
  printf 'upstream\n' > "$src/$path"
done
git -C "$src" add -A
git -C "$src" commit -q -m pin
write_pin "$repo" 150.0.1.1 "$(git -C "$src" rev-parse HEAD)"
git -C "$src" checkout -q -b stedding-work
for path in $branded; do printf 'branded\n' > "$src/$path"; done
export CHROMIUM_ROOT="$WORK/chromium"

capture "$WORK/out" "$repo/tooling/status"
has "$WORK/out" '^checkout: .*, 0 uncommitted \(branding excluded\)$' ||
  fail "branding counted as work: $(grep -m1 '^checkout:' "$WORK/out")"

printf 'work\n' >> "$src/chrome/browser/work.cc"
printf 'new\n' > "$src/chrome/browser/new.cc"
capture "$WORK/out" "$repo/tooling/status"
has "$WORK/out" '^checkout: .*, 2 uncommitted \(branding excluded\)$' ||
  fail "an edit and a new file: $(grep -m1 '^checkout:' "$WORK/out")"

finish
