#!/usr/bin/env bash
# tooling/apply-branding brands every icon the Linux packages install. The .deb and
# .rpm take product_logo_16.png and product_logo_32.png from
# chrome/app/theme/default_100_percent/chromium/linux/ (chrome/installer/linux/BUILD.gn),
# which no row of the asset map named: those two stayed Chromium's.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh apply-branding
write_pin "$repo" 150.0.1.1
# The brand's images are this repository's, whichever tooling is under test.
ln -s "$(cd "$TESTS_DIR/../.." && pwd)/branding" "$repo/branding"
mkdir -p "$repo/tooling/brand"
printf 'import sys\nsys.exit(0)\n' > "$repo/tooling/brand/product_name.py"

# A checkout with every destination the asset map names, and the Linux package's two.
export CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
make_repo "$src"
linux=chrome/app/theme/default_100_percent/chromium/linux
# shellcheck disable=SC2016  # the map's own $THEME_DIR, a literal here
sed -n '/^    ASSETS="$/,/^"$/p' "$repo/tooling/apply-branding" | sed '1d;$d' |
  sed 's|\$THEME_DIR|chrome/app/theme/chromium|' |
  while IFS='|' read -r from to; do
    [ -n "$from" ] || continue
    if [ -d "$repo/branding/$from" ]; then
      mkdir -p "$src/$to"
    else
      mkdir -p "$src/$(dirname "$to")"
      echo "chromium's" > "$src/$to"
    fi
  done
mkdir -p "$src/$linux"
for size in 16 32; do echo "chromium's" > "$src/$linux/product_logo_$size.png"; done
git -C "$src" add -A
git -C "$src" commit -q -m "upstream"

capture "$WORK/apply.out" "$repo/tooling/apply-branding"
[ "$RC" -eq 0 ] || fail "apply-branding exited $RC: $(tail -1 "$WORK/apply.out")"
for size in 16 32; do
  cmp -s "$repo/branding/product_logo/scaled_100/product_logo_$size.png" "$src/$linux/product_logo_$size.png" ||
    fail "$linux/product_logo_$size.png is still Chromium's"
done
finish
