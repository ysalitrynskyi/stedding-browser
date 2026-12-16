#!/usr/bin/env bash
# The branding is applied over the series, never committed into it. tooling/apply-patches
# told a tree that held only the branding to commit it onto stedding-work and export it;
# it points to apply-branding --revert now. tooling/update-patches exported a commit that
# carried branding files; it refuses one now and leaves patches/ as it was. The paths
# both know as the branding are lib.sh's BRANDING_PATHS_ERE, and every destination of
# apply-branding's asset map is one of them.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

tag=100.0.1.2
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh apply-patches update-patches apply-branding
export DEPOT_TOOLS_DIR="$WORK/depot_tools" CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
mkdir -p "$DEPOT_TOOLS_DIR"
make_repo "$src"
mkdir -p "$src/chrome/browser" "$src/chrome/app/theme/chromium"
echo "int main() {}" > "$src/chrome/browser/work.cc"
echo "PRODUCT_FULLNAME=Chromium" > "$src/chrome/app/theme/chromium/BRANDING"
mkdir -p "$src/components/strings"
crashed="$src/components/new_or_sad_tab_strings.grdp"
echo "Restart Chromium" > "$crashed"
echo "Relancer Chromium" > "$src/components/strings/components_strings_fr.xtb"
git -C "$src" add -A
git -C "$src" commit -q -m "upstream"
git -C "$src" tag "$tag"
git -C "$src" checkout -q -b stedding-work
write_pin "$repo" "$tag" "$(git -C "$src" rev-parse HEAD)"
mkdir -p "$repo/patches" "$repo/branding"

# Every asset destination is a branding path.
# shellcheck disable=SC2016  # expanded by the bash that sources lib.sh
ere="$(STEDDING_ROOT="$repo" "$TEST_BASH" -c '. "$1/tooling/lib.sh"; printf %s "${BRANDING_PATHS_ERE:-}"' _ "$repo")"
if [ -z "$ere" ]; then
  fail "lib.sh names no BRANDING_PATHS_ERE"
else
  # shellcheck disable=SC2016  # the map's own $THEME_DIR, a literal here
  sed -n '/^    ASSETS="$/,/^"$/p' "$repo/tooling/apply-branding" | sed '1d;$d' |
    sed 's|\$THEME_DIR|chrome/app/theme/chromium|' | cut -d'|' -f2 | grep . > "$WORK/destinations"
  while IFS= read -r dst; do
    printf '%s\n' "$dst" | grep -q -E "$ere" || fail "apply-branding's $dst is not a branding path"
  done < "$WORK/destinations"
  # And every string table product_name.py rewrites, with its translations.
  PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$TOOLING/brand" python3 -c '
import product_name as p
print("\n".join(sorted(set(p.TABLES) | {x.replace("*", "fr") for x in p.TABLES.values()})))' > "$WORK/tables"
  [ -s "$WORK/tables" ] || fail "product_name.py names no tables"
  while IFS= read -r table; do
    printf '%s\n' "$table" | grep -q -E "$ere" || fail "product_name.py's $table is not a branding path"
  done < "$WORK/tables"
fi

# A tree holding only the branding: the hint is apply-branding --revert.
echo "PRODUCT_FULLNAME=Stedding" > "$src/chrome/app/theme/chromium/BRANDING"
capture "$WORK/branded.out" "$repo/tooling/apply-patches"
[ "$RC" -ne 0 ] || fail "apply-patches over the branding exited 0"
has "$WORK/branded.out" 'apply-branding --revert' || fail "apply-patches over the branding: no hint to revert it"
has "$WORK/branded.out" 'run tooling/update-patches' && fail "apply-patches over the branding says to export it"
git -C "$src" checkout -q -- .

# --revert takes off the renamed strings too, and leaves work alone. On 2026-12-16 it left
# 255 string files renamed, which tooling/update-pin then took for somebody's work.
echo "PRODUCT_FULLNAME=Stedding" > "$src/chrome/app/theme/chromium/BRANDING"
echo "Restart Stedding" > "$crashed"
echo "Relancer Stedding" > "$src/components/strings/components_strings_fr.xtb"
echo "// work" >> "$src/chrome/browser/work.cc"
capture "$WORK/revert.out" "$repo/tooling/apply-branding" --revert
[ "$RC" -eq 0 ] || fail "apply-branding --revert exited $RC"
[ "$(git -C "$src" diff --name-only)" = chrome/browser/work.cc ] || fail "apply-branding --revert left: $(git -C "$src" diff --name-only | tr '\n' ' ')"
git -C "$src" checkout -q -- .

# A commit carrying a branding file: refused, patches/ untouched.
echo "keep" > "$repo/patches/0001-old.patch"
echo "PRODUCT_FULLNAME=Stedding" > "$src/chrome/app/theme/chromium/BRANDING"
echo "// work" >> "$src/chrome/browser/work.cc"
git -C "$src" add -A
git -C "$src" commit -q -m "work and the branding" -m "Why: a test." -m "Removable when: never."
capture "$WORK/export.out" "$repo/tooling/update-patches"
[ "$RC" -ne 0 ] || fail "update-patches exported a commit carrying the branding"
[ "$(cat "$repo/patches/0001-old.patch" 2>/dev/null)" = keep ] || fail "update-patches rewrote patches/ over a branded commit"
finish
