#!/usr/bin/env bash
# tooling/publish-release refused a release that already held one of this machine's files, so
# an upload that stopped half way could not be run again (S-706). A file that is up is passed
# over when it is this very file, by its SHA-256, and only the rest go up; another build of
# it is refused. A release that has them all is not refused either: its files were sent ahead
# into the draft, or the run ended after them, and the notes and the site are left (S-766).
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh publish-release
write_pin "$repo" 150.0.1.1
printf '0.9.1\n' > "$repo/VERSION"
mkdir -p "$repo/docs/release-notes" "$repo/patches" "$repo/dist"
printf 'From 0\nSubject: x\n' > "$repo/patches/0001-x.patch"
printf 'dist/\n' > "$repo/.gitignore"
sum() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1"; else sha256sum "$1"; fi | cut -d' ' -f1; }
image="$repo/dist/Stedding-0.9.1-arm64.dmg"
printf 'the image\n' > "$image"
printf '%s  %s\n' "$(sum "$image")" "$(basename "$image")" > "$image.sha256"
printf '# Stedding 0.9.1\n\nOn Chromium 150.0.1.1.\n\n%s\n' "$(sum "$image")" > "$repo/docs/release-notes/v0.9.1.md"
git -C "$repo" remote add origin https://github.com/test/stedding
git -C "$repo" add -A
git -C "$repo" commit -q -m "0.9.1"
git -C "$repo" rev-parse HEAD:patches > "$WORK/tagged"
cp "$repo/docs/release-notes/v0.9.1.md" "$WORK/body"
# The release as it stands; what it holds is in $WORK/up, a name and a digest a line.
stub gh <<GH
case "\$1 \$2" in
  "auth status") exit 0 ;;
  "repo view") echo WRITE; exit 0 ;;
  "api repos/test/stedding/releases/latest") case "\$*" in *tag_name*) echo v0.9.0 ;; *) echo '{"tag_name":"v0.9.0"}' ;; esac; exit 0 ;;
  "api repos/test/stedding/git/trees/v0.9.1") cat "$WORK/tagged"; exit 0 ;;
  "workflow run") echo "\$*" >> "$WORK/calls"; exit 0 ;;
  "release edit" | "release upload") echo "\$*" >> "$WORK/calls"; exit 0 ;;
  "release view")
    case "\$*" in
      *assets*digest*) cat "$WORK/up" ;;
      *assets*) cut -d' ' -f1 "$WORK/up" ;;
      *isDraft*) echo "false false" ;;
      *body*) cat "$WORK/body" ;;
    esac
    exit 0 ;;
esac
exit 1
GH
tag_lines() { grep -a -E '^  tag ' "$WORK/$1.out" | tr '\n' ' '; }
windows="Stedding-0.9.1-win-x64.exe sha256:$(printf 'a1%.0s' $(seq 32))"

printf '%s\n%s sha256:%s\n' "$windows" "$(basename "$image")" "$(sum "$image")" > "$WORK/up"
capture "$WORK/half.out" "$repo/tooling/publish-release" --check
case "$(tag_lines half)" in
  *REFUSED* | *"ALREADY RELEASED"*) fail "an upload that stopped half way is refused: $(tag_lines half)" ;;
  *"1 of this machine's 2 files"*) ;;
  *) fail "no word on what is up already: $(tag_lines half)" ;;
esac

printf '%s\n%s sha256:%s\n' "$windows" "$(basename "$image")" "$(printf 'b2%.0s' $(seq 32))" > "$WORK/up"
capture "$WORK/another.out" "$repo/tooling/publish-release" --check
case "$(tag_lines another)" in
  *REFUSED*"another $(basename "$image")"*) ;;
  *) fail "another build of the image is up and it is not refused: $(tag_lines another)" ;;
esac

{ printf '%s\n' "$windows"
  for f in "$image" "$image.sha256"; do printf '%s sha256:%s\n' "$(basename "$f")" "$(sum "$f")"; done
} > "$WORK/up"
capture "$WORK/whole.out" "$repo/tooling/publish-release" --check
case "$(tag_lines whole)" in
  *REFUSED*) fail "a release that has every file is refused: $(tag_lines whole)" ;;
  *"ALREADY RELEASED"*) ;;
  *) fail "no word that every file is up: $(tag_lines whole)" ;;
esac
# Run for real, it sends nothing, brings the notes up to date and has the site built again.
printf 'The newest release is **0.9.1**.\n' > "$repo/README.md"
printf 'tree aaaa\n' > "$repo/patches/series.tree"
printf 'mac-arm64 release\n' > "$repo/tooling/shipping-config"
git -C "$repo" add -A
git -C "$repo" commit -q -m "as released"
git -C "$repo" rev-parse HEAD:patches > "$WORK/tagged"
# The commit as pushed, and a remote that cannot be reached.
git -C "$repo" config protocol.allow never
git -C "$repo" update-ref refs/remotes/origin/main HEAD
printf 'version=0.9.1\nplatform=mac-arm64\nconfig=release\npatches=%s\ntree=aaaa\nsigning=developer-id\n' \
  "$(git -C "$repo" rev-parse HEAD:patches)" > "$image.build"
: > "$WORK/calls"
capture "$WORK/rest.out" "$repo/tooling/publish-release"
[ "$RC" -eq 0 ] || fail "with every file up the rest is not done: $(tail -3 "$WORK/rest.out" | tr '\n' ' ')"
grep -q '^release upload' "$WORK/calls" && fail "a file that is up is sent again"
grep -q '^release edit v0.9.1 .*--notes-file' "$WORK/calls" || fail "the notes are not brought up to date"
grep -q '^workflow run rebuild.yml' "$WORK/calls" || fail "the site is not built again"
finish
