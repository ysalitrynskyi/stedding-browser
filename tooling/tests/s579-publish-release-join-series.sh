#!/usr/bin/env bash
# tooling/publish-release joins a release the other platform made, adding this machine's
# image to the tag it cut. It never compared the series: an image built after a fix was
# folded went up beside one built before it, and one version shipped two builds (ADR
# 0044, point 3; BACKLOG S-579, the 2026-11-22 review's unread chunk T05). The tag's
# patches/ must be this commit's.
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
    esac
    exit 0 ;;
esac
exit 1
GH
tag_line() { grep -a -E '^  tag ' "$WORK/$1.out" | tail -1; }

echo 1111111111111111111111111111111111111111 > "$WORK/tagged"
capture "$WORK/other.out" "$repo/tooling/publish-release" --check
case "$(tag_line other)" in
  *REFUSED*"another series"*) ;;
  *) fail "joined a tag cut at another series: $(tag_line other)" ;;
esac

git -C "$repo" rev-parse HEAD:patches > "$WORK/tagged"
capture "$WORK/same.out" "$repo/tooling/publish-release" --check
case "$(tag_line same)" in
  *REFUSED* | *MISSING*) fail "refused a tag cut at this series: $(tag_line same)" ;;
  *"would be added"*) ;;
  *) fail "no word on joining the tag: $(tag_line same)" ;;
esac
finish
