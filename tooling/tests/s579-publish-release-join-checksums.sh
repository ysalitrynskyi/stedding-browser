#!/usr/bin/env bash
# tooling/publish-release joins a release the other platform made, adding this machine's
# image and replacing the release's notes with this commit's. Notes from before the other
# platform's commit erased the checksums it had published. Joining is refused while the
# release's notes carry a checksum this commit's notes lack (S-579 T05-04).
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh publish-release
write_pin "$repo" 150.0.1.1
printf '0.9.1\n' > "$repo/VERSION"
mkdir -p "$repo/docs/release-notes" "$repo/patches"
printf '# Stedding 0.9.1\n\nOn Chromium 150.0.1.1.\n' > "$repo/docs/release-notes/v0.9.1.md"
printf 'From 0\nSubject: x\n' > "$repo/patches/0001-x.patch"
git -C "$repo" remote add origin https://github.com/test/stedding
git -C "$repo" add -A
git -C "$repo" commit -q -m "0.9.1"
# The release Windows made: published, its installer up; the series of its tag in
# $WORK/tagged.
stub gh <<GH
case "\$1 \$2" in
  "auth status") exit 0 ;;
  "repo view") echo WRITE; exit 0 ;;
  "api repos/test/stedding/releases/latest") echo '{"tag_name":"v0.9.0"}'; exit 0 ;;
  "api repos/test/stedding/git/trees/v0.9.1") cat "$WORK/tagged"; exit 0 ;;
  "release view")
    case "\$*" in
      *assets*) echo Stedding-0.9.1-win-x64.exe ;;
      *isDraft*) echo "false false" ;;
      *body*) cat "$WORK/body" ;;
    esac
    exit 0 ;;
esac
exit 1
GH
tag_line() { grep -a -E '^  tag ' "$WORK/$1.out" | tail -1; }
git -C "$repo" rev-parse HEAD:patches > "$WORK/tagged"
windows_sum="$(printf 'a1%.0s' $(seq 32))"
printf '# Stedding 0.9.1\n\nStedding-0.9.1-win-x64.exe: %s\n' "$windows_sum" > "$WORK/body"

capture "$WORK/stale.out" "$repo/tooling/publish-release" --check
case "$(tag_line stale)" in
  *REFUSED*"${windows_sum:0:12}"*) ;;
  *) fail "joined with notes that drop the Windows checksum: $(tag_line stale)" ;;
esac

printf '\nStedding-0.9.1-win-x64.exe: %s\n' "$windows_sum" >> "$repo/docs/release-notes/v0.9.1.md"
git -C "$repo" commit -q -am "notes with Windows' checksum"
git -C "$repo" rev-parse HEAD:patches > "$WORK/tagged"
capture "$WORK/whole.out" "$repo/tooling/publish-release" --check
case "$(tag_line whole)" in
  *REFUSED* | *MISSING*) fail "refused notes that carry every checksum: $(tag_line whole)" ;;
  *"would be added"*) ;;
  *) fail "no word on joining the tag: $(tag_line whole)" ;;
esac
finish
