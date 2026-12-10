#!/usr/bin/env bash
# patches/series.tree: tooling/update-patches records the tree the working branch had over
# its base when it exported patches/, and tooling/apply-patches --check rebuilds the tree
# from patches/ alone and compares. Before it, a patch edited by hand that still applied
# passed --check, and nothing said the series no longer made the tree it was exported from.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

tag=100.0.1.2
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh apply-patches update-patches
export DEPOT_TOOLS_DIR="$WORK/depot_tools" CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
mkdir -p "$DEPOT_TOOLS_DIR" "$repo/patches"
make_repo "$src"
mkdir -p "$src/chrome/browser"
printf 'int a = 1;\nint b = 2;\n' > "$src/chrome/browser/work.cc"
git -C "$src" add -A
git -C "$src" commit -q -m "upstream"
git -C "$src" tag "$tag"
write_pin "$repo" "$tag" "$(git -C "$src" rev-parse HEAD)"
git -C "$src" checkout -q -b stedding-work
for n in 1 2; do
  echo "int stedding_$n = $n;" >> "$src/chrome/browser/work.cc"
  echo "part $n" > "$src/chrome/browser/stedding_$n.cc"
  git -C "$src" add -A
  git -C "$src" commit -q -m "work: part $n" -m "Why: a test." -m "Removable when: never."
done
tip_tree="$(git -C "$src" rev-parse 'HEAD^{tree}')"

capture "$WORK/export.out" "$repo/tooling/update-patches"
[ "$RC" -eq 0 ] || fail "update-patches exited $RC: $(tail -1 "$WORK/export.out")"
if [ ! -f "$repo/patches/series.tree" ]; then
  fail "update-patches wrote no patches/series.tree"
else
  grep -q "^tree $tip_tree\$" "$repo/patches/series.tree" || fail "patches/series.tree does not hold the branch's tree"
  grep -q "^base $(git -C "$src" rev-parse "$tag^{commit}")\$" "$repo/patches/series.tree" ||
    fail "patches/series.tree does not hold the base"
fi

capture "$WORK/check.out" "$repo/tooling/apply-patches" --check
[ "$RC" -eq 0 ] || fail "--check on the exported series exited $RC: $(tail -1 "$WORK/check.out")"
has "$WORK/check.out" 'rebuild the exported tree' || fail "--check does not say the tree was rebuilt"

# A patch edited by hand that still applies: --check fails.
first="$(find "$repo/patches" -name '0001-*.patch' | head -1)"
sed 's/^+part 1$/+part one/' "$first" > "$WORK/edited" && mv "$WORK/edited" "$first"
grep -q '^+part one$' "$first" || fail "the test could not edit the patch"
capture "$WORK/edited.out" "$repo/tooling/apply-patches" --check
[ "$RC" -ne 0 ] || fail "--check passed a patch edited by hand"
finish
