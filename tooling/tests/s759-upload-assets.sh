#!/usr/bin/env bash
# `gh release create` with files sends them over one connection, crawling on a line that loses
# packets, and takes the whole release back when one fails (S-759). tooling/upload-assets sends
# each file on its own and tries it again until GitHub holds it whole; tooling/publish-release
# and tooling/publish-side make a draft, fill it and publish it last. When a file cannot go up
# a side release leaves nothing behind; a release keeps its draft, which may hold the other
# machines' files by then, and the next run goes on with it (S-766: it deleted them all). A
# publishing whose answer was lost is found done. tooling/publish-side takes no .sha256 it is given for a file: with those
# of an earlier run each went up twice under one name, which ended the release.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

export STEDDING_UPLOAD_WAIT_S=0
stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh publish-release publish-side upload-assets || finish
write_pin "$repo" 150.0.1.1
printf '0.9.1\n' > "$repo/VERSION"
mkdir -p "$repo/docs/release-notes" "$repo/patches" "$repo/dist"
printf 'From 0\nSubject: x\n' > "$repo/patches/0001-x.patch"
printf 'dist/\n' > "$repo/.gitignore"
printf 'The newest release is **0.9.1**.\n' > "$repo/README.md"
printf 'tree aaaa\n' > "$repo/patches/series.tree"
printf 'mac-arm64 release\n' > "$repo/tooling/shipping-config"
sum() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1"; else sha256sum "$1"; fi | cut -d' ' -f1; }
image="$repo/dist/Stedding-0.9.1-arm64.dmg"
printf 'the image\n' > "$image"
printf '%s  %s\n' "$(sum "$image")" "$(basename "$image")" > "$image.sha256"

# A GitHub with one release: $WORK/gh/state (none, draft, published) and the files it holds,
# each with its digest. $WORK/gh/lost names files whose first upload arrives while its answer
# does not; $WORK/gh/broken, files that never arrive; $WORK/gh/target is the draft's commit.
# $WORK/gh/edit says how making it public goes: "lost" (done, its answer lost) or "refused".
mkdir -p "$WORK/gh/files"
export GH_DIR="$WORK/gh"
stub gh <<'GH'
sum() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1"; else sha256sum "$1"; fi | cut -d' ' -f1; }
state="$(cat "$GH_DIR/state" 2>/dev/null || echo none)"
case "$1 $2" in
  "auth status") exit 0 ;;
  "repo view") echo WRITE ;;
  "api repos/test/stedding/releases/latest") case "$*" in *tag_name*) echo v0.9.0 ;; *) echo '{"tag_name":"v0.9.0"}' ;; esac ;;
  "release list") exit 0 ;;
  "release view")
    [ "$state" != none ] || exit 1
    case "$*" in
      *digest*) for f in "$GH_DIR"/files/*; do [ -f "$f" ] && echo "$(basename "$f") sha256:$(cat "$f")"; done ;;
      *targetCommitish*) cat "$GH_DIR/target" ;;
      *isDraft*isPrerelease*) [ "$state" = draft ] && echo "true false" || echo "false false" ;;
      *isDraft*) [ "$state" = draft ] && echo true || echo false ;;
      *url*) echo https://example.com/release ;;
    esac
    exit 0 ;;
  "release create")
    echo "$*" >> "$GH_DIR/calls"
    case " $* " in *" --draft "*) echo draft > "$GH_DIR/state" ;; *) echo published > "$GH_DIR/state" ;; esac ;;
  "release edit")
    echo "$*" >> "$GH_DIR/calls"
    case "$*" in *--draft=false*) how="$(cat "$GH_DIR/edit" 2>/dev/null || true)" ;; *) exit 0 ;; esac
    [ "$how" = refused ] || echo published > "$GH_DIR/state"
    [ -z "$how" ] || { echo "connection reset" >&2; exit 1; } ;;
  "release delete")
    echo "$*" >> "$GH_DIR/calls"; rm -f "$GH_DIR"/files/*; echo none > "$GH_DIR/state" ;;
  "release upload")
    [ "$state" != none ] || exit 1
    for file in "$@"; do :; done
    name="$(basename "$file")"
    echo "$name" >> "$GH_DIR/uploads"
    if grep -qxF "$name" "$GH_DIR/broken" 2>/dev/null; then exit 1; fi
    sum "$file" > "$GH_DIR/files/$name"
    if grep -qxF "$name" "$GH_DIR/lost" 2>/dev/null && [ "$(grep -cxF "$name" "$GH_DIR/uploads")" -eq 1 ]; then
      echo "ReleaseAsset.name already exists" >&2; exit 1
    fi ;;
  *) exit 1 ;;
esac
GH
github() { # github STATE: as new, its release in this state.
  rm -rf "$GH_DIR"; mkdir -p "$GH_DIR/files"; echo "$1" > "$GH_DIR/state"; : > "$GH_DIR/uploads"; : > "$GH_DIR/calls"
}
sent() { grep -cxF "$1" "$GH_DIR/uploads" || true; }

# One file whose answer is lost, one that is up already, one with another build under its name.
for f in one two three four "with space"; do echo "$f" > "$WORK/$f"; done
github published
echo one > "$GH_DIR/lost"
sum "$WORK/two" > "$GH_DIR/files/two"
echo another > "$GH_DIR/files/three"
capture "$WORK/some.out" "$repo/tooling/upload-assets" test/stedding v0.9.1 "$WORK/one" "$WORK/two" "$WORK/three" "$WORK/four"
[ "$RC" -eq 0 ] || fail "a lost answer ends the upload: $(tail -2 "$WORK/some.out" | tr '\n' ' ')"
for f in one two three four; do
  [ "$(cat "$GH_DIR/files/$f" 2>/dev/null)" = "$(sum "$WORK/$f")" ] || fail "$f is not up whole"
done
[ "$(sent one)" -eq 1 ] || fail "a file that arrived is sent again ($(sent one) times)"
[ "$(sent two)" -eq 0 ] || fail "a file that is up is sent again"

# A name GitHub would change could never be found as sent: nothing goes up.
github published
capture "$WORK/name.out" "$repo/tooling/upload-assets" test/stedding v0.9.1 "$WORK/one" "$WORK/with space"
[ "$RC" -ne 0 ] || fail "a name GitHub would change is taken"
[ ! -s "$GH_DIR/uploads" ] || fail "a name GitHub would change is refused after files went up"

# One that cannot go up: said, and the others go up all the same.
github published
echo two > "$GH_DIR/broken"
capture "$WORK/broken.out" "$repo/tooling/upload-assets" test/stedding v0.9.1 "$WORK/one" "$WORK/two" "$WORK/three"
[ "$RC" -ne 0 ] || fail "a file that never arrived is taken for up"
has "$WORK/broken.out" 'two is not on v0.9.1' || fail "it does not name the file: $(tail -2 "$WORK/broken.out" | tr '\n' ' ')"
[ -f "$GH_DIR/files/three" ] || fail "one broken file holds the others back"

# The two that make a release: a draft first, published once it holds every file.
notes="$repo/docs/release-notes/v0.9.1.md"
printf '# Stedding 0.9.1\n\nOn Chromium 150.0.1.1.\n\n%s\n' "$(sum "$image")" > "$notes"
git -C "$repo" add -A
git -C "$repo" commit -q -m "0.9.1"
# The release's commit as pushed, and a remote that cannot be reached.
git -C "$repo" remote add origin https://github.com/test/stedding
git -C "$repo" config protocol.allow never
git -C "$repo" update-ref refs/remotes/origin/main HEAD
printf 'version=0.9.1\nplatform=mac-arm64\nconfig=release\npatches=%s\ntree=aaaa\nsigning=developer-id\n' \
  "$(git -C "$repo" rev-parse HEAD:patches)" > "$image.build"
release() { # release NAME COMMAND...
  local name="$1"
  shift
  capture "$WORK/$name.out" "$@"
}
made_whole() {
  [ "$RC" -eq 0 ] || fail "$1: $(tail -3 "$WORK/$1.out" | tr '\n' ' ')"
  [ "$(cat "$GH_DIR/state")" = published ] || fail "$1: the release is $(cat "$GH_DIR/state")"
  head -1 "$GH_DIR/calls" | matches -e ' --draft ' || fail "$1: it is public before it holds its files"
  [ -f "$GH_DIR/files/$2" ] && [ -f "$GH_DIR/files/$2.sha256" ] || fail "$1: a file is missing"
}
taken_back() {
  [ "$RC" -ne 0 ] || fail "$1: a file did not go up and it says published"
  [ "$(cat "$GH_DIR/state")" = none ] || fail "$1: it leaves a release behind, $(cat "$GH_DIR/state")"
}
dmg="$(basename "$image")"
github none; echo "$dmg.sha256" > "$GH_DIR/lost"
release main "$repo/tooling/publish-release"
made_whole main "$dmg"
tail -1 "$GH_DIR/calls" | matches -e ' --latest' || fail "the main release is not made the latest: $(tail -1 "$GH_DIR/calls")"
github none; echo "$dmg" > "$GH_DIR/broken"
echo other > "$GH_DIR/files/Stedding-0.9.1-win-x64.exe"
git -C "$repo" rev-parse HEAD > "$GH_DIR/target"
release main-broken "$repo/tooling/publish-release"
[ "$RC" -ne 0 ] || fail "main-broken: a file did not go up and it says published"
[ "$(cat "$GH_DIR/state")" = draft ] || fail "main-broken: the release is $(cat "$GH_DIR/state"), not a draft"
[ -f "$GH_DIR/files/Stedding-0.9.1-win-x64.exe" ] || fail "main-broken: another machine's file is gone"
# Run again, it goes on with that draft and sends only what is missing.
rm "$GH_DIR/broken"; : > "$GH_DIR/uploads"
release main-again "$repo/tooling/publish-release"
made_whole main-again "$dmg"
[ "$(sent "$dmg.sha256")" -eq 0 ] || fail "main-again: a file that is up is sent again"
[ "$(grep -c '^release create' "$GH_DIR/calls")" -eq 1 ] || fail "main-again: it makes a second release"
# A draft of another commit is not taken for this one.
github draft; echo 1111111111111111111111111111111111111111 > "$GH_DIR/target"
release main-other "$repo/tooling/publish-release"
[ "$RC" -ne 0 ] || fail "main-other: a draft of another commit is taken for this one"
[ "$(cat "$GH_DIR/state")" = draft ] || fail "main-other: a draft of another commit is published"
# Made public with its answer lost: published. Refused: a draft, and it says so.
github none; echo lost > "$GH_DIR/edit"
release main-lost "$repo/tooling/publish-release"
made_whole main-lost "$dmg"
github none; echo refused > "$GH_DIR/edit"
release main-refused "$repo/tooling/publish-release"
[ "$RC" -ne 0 ] || fail "main-refused: a draft is taken for published"
has "$WORK/main-refused.out" 'still a draft' || fail "main-refused: it does not say the release is a draft"

echo "for a tester" > "$WORK/side.md"
side="$WORK/Stedding-side-try-0.9.1-arm64.dmg"
echo side > "$side"
github none; echo "$(basename "$side").sha256" > "$GH_DIR/lost"
echo "of an earlier run" > "$side.sha256"
release side "$repo/tooling/publish-side" try 0.9.1 --notes "$WORK/side.md" "$side" "$side.sha256"
made_whole side "$(basename "$side")"
[ ! -f "$GH_DIR/files/$(basename "$side").sha256.sha256" ] || fail "an earlier run's .sha256 goes up as a file"
tail -1 "$GH_DIR/calls" | matches -e '--prerelease --latest=false' || fail "a side release is not kept off the latest: $(tail -1 "$GH_DIR/calls")"
github none; basename "$side" > "$GH_DIR/broken"
release side-broken "$repo/tooling/publish-side" try 0.9.1 --notes "$WORK/side.md" "$side"
taken_back side-broken
github none; echo lost > "$GH_DIR/edit"
release side-lost "$repo/tooling/publish-side" try 0.9.1 --notes "$WORK/side.md" "$side"
made_whole side-lost "$(basename "$side")"
finish
