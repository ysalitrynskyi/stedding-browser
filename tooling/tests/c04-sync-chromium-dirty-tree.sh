#!/usr/bin/env bash
# tooling/sync-chromium refuses to move a checkout whose tracked files hold changes of
# somebody's: its `git checkout -f` puts every tracked file back to the tag, and those
# changes were lost. What the tooling itself leaves changed there (the branding, its
# string tables and translations, chrome/VERSION) does not stop it. A new checkout, with
# no commit or no index yet, is made as before.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_free_space
tag=100.0.1.2
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh sync-chromium

# Upstream: a bare repository with the tag. The cache's address and Chromium's own both
# lead to it, so nothing reaches the network.
up="$WORK/upstream"
make_repo "$up"
mkdir -p "$up/chrome/browser" "$up/chrome/app/theme/chromium" "$up/chrome/app/resources"
echo "int main() {}" > "$up/chrome/browser/work.cc"
echo "PRODUCT_FULLNAME=Chromium" > "$up/chrome/app/theme/chromium/BRANDING"
echo "<translation>Chromium</translation>" > "$up/chrome/app/resources/chromium_strings_de.xtb"
echo "MAJOR=100" > "$up/chrome/VERSION"
git -C "$up" add -A
git -C "$up" commit -q -m "upstream"
git -C "$up" tag "$tag"
git clone -q --bare "$up" "$WORK/upstream.git"
git config --global url."file://$WORK/upstream.git".insteadOf https://chromium.googlesource.com/chromium/src.git
write_pin "$repo" "$tag" "$(git -C "$up" rev-parse HEAD)"

export DEPOT_TOOLS_DIR="$WORK/depot_tools"
export CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
mkdir -p "$DEPOT_TOOLS_DIR"
for tool in gclient git-cache; do
  cat > "$DEPOT_TOOLS_DIR/$tool" <<EOF
#!/usr/bin/env bash
echo "$tool \$*" >> "$WORK/calls.log"
[ "$tool \${1:-}" = "git-cache exists" ] && echo "$WORK/upstream.git"
exit 0
EOF
  chmod +x "$DEPOT_TOOLS_DIR/$tool"
done

sync() { capture "$WORK/$1.out" "$repo/tooling/sync-chromium" --nohooks; }

# A new checkout: none at all.
sync fresh
[ "$RC" -eq 0 ] || fail "a new checkout: exited $RC: $(tail -1 "$WORK/fresh.out")"
[ "$(git -C "$src" rev-parse HEAD 2>/dev/null)" = "$(git -C "$up" rev-parse HEAD)" ] ||
  fail "a new checkout is not at $tag"

# Work in a tracked file, beside the branding: refused, and the work is still there.
git -C "$src" checkout -q -b stedding-work
echo "// a fix in progress" >> "$src/chrome/browser/work.cc"
echo "PRODUCT_FULLNAME=Stedding" > "$src/chrome/app/theme/chromium/BRANDING"
sync dirty
[ "$RC" -ne 0 ] || fail "with chrome/browser/work.cc changed: exited 0"
grep -q "a fix in progress" "$src/chrome/browser/work.cc" ||
  fail "the change to chrome/browser/work.cc was lost"
has "$WORK/dirty.out" 'chrome/browser/work\.cc' || fail "the refusal does not name chrome/browser/work.cc"
has "$WORK/dirty.out" 'BRANDING' && fail "the refusal names the branding, which is not work"

# The branding, a translation and chrome/VERSION alone: synced.
git -C "$src" checkout -q -- chrome/browser/work.cc
echo "<translation>Stedding</translation>" > "$src/chrome/app/resources/chromium_strings_de.xtb"
echo "MAJOR=100 MINOR=702" > "$src/chrome/VERSION"
sync branded
[ "$RC" -eq 0 ] || fail "with the branding alone changed: exited $RC: $(tail -1 "$WORK/branded.out")"
finish
