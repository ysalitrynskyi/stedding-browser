#!/usr/bin/env bash
# tooling/publish-appcast commits the Mac's feed, and nothing else that happens to be
# staged: a pause, a resume and an offer each commit with a pathspec, so a staged file
# stays staged and out of the commit that main is pushed with.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_appcast_repo "$repo" 0.2.0 0.2.1
echo "notes" > "$repo/notes.txt"
git -C "$repo" add notes.txt
git -C "$repo" commit -q -m "notes"
# Somebody's change, staged before each run of the script.
stage_notes() {
  echo "a change of somebody's" >> "$repo/notes.txt"
  git -C "$repo" add notes.txt
}

# A commit made by the script holds updates/ alone, and notes.txt is still staged.
only_the_feed() {
  local what="$1" before="$2" head
  head="$(git -C "$repo" rev-parse HEAD)"
  if [ "$head" = "$before" ]; then
    fail "$what: no commit"
    return
  fi
  if changed_in "$repo" HEAD | matches -v '^updates/'; then
    fail "$what: the commit holds $(changed_in "$repo" HEAD | grep -v '^updates/' | paste -sd' ' -) too"
  fi
  git -C "$repo" diff --cached --name-only | matches -x notes.txt ||
    fail "$what: notes.txt is no longer staged"
}

stage_notes
before="$(git -C "$repo" rev-parse HEAD)"
capture "$WORK/pause.out" "$repo/tooling/publish-appcast" --pause 0.2.1
[ "$RC" -eq 0 ] || fail "--pause 0.2.1 exited $RC: $(tail -1 "$WORK/pause.out")"
only_the_feed "--pause" "$before"
[ -f "$repo/updates/paused/appcast-0.2.1.json" ] || fail "--pause left no updates/paused/appcast-0.2.1.json"

stage_notes
before="$(git -C "$repo" rev-parse HEAD)"
capture "$WORK/resume.out" "$repo/tooling/publish-appcast" --resume 0.2.1
[ "$RC" -eq 0 ] || fail "--resume 0.2.1 exited $RC: $(tail -1 "$WORK/resume.out")"
only_the_feed "--resume" "$before"
git -C "$repo" ls-files --error-unmatch updates/paused/appcast-0.2.1.json >/dev/null 2>&1 &&
  fail "--resume left updates/paused/appcast-0.2.1.json in the repository"

# A feed with uncommitted changes of its own is refused: the commit would carry them.
echo "<!-- an edit of somebody's -->" >> "$repo/updates/appcast.xml"
before="$(git -C "$repo" rev-parse HEAD)"
capture "$WORK/dirty.out" "$repo/tooling/publish-appcast" --pause 0.2.1
[ "$RC" -ne 0 ] || fail "--pause with the feed changed by hand exited 0"
[ "$(git -C "$repo" rev-parse HEAD)" = "$before" ] || fail "--pause committed a feed changed by hand"
git -C "$repo" checkout -q -- updates/appcast.xml

# The offer reads the image's Info.plist with /usr/libexec/PlistBuddy: the Mac's alone.
if [ ! -x /usr/libexec/PlistBuddy ]; then
  note "the offer's part runs on macOS only (PlistBuddy)"
  finish
fi
printf '0.2.2\n' > "$repo/VERSION"
git -C "$repo" commit -q -m "0.2.2" -- VERSION
mkdir -p "$repo/dist" "$WORK/app/Stedding.app/Contents/Frameworks/Sparkle.framework"
dmg="$repo/dist/Stedding-0.2.2-arm64.dmg"
head -c 4096 /dev/urandom > "$dmg"
printf '%s  %s\n' "$(shasum -a 256 "$dmg" | cut -d' ' -f1)" "$(basename "$dmg")" > "$dmg.sha256"
cat > "$WORK/app/Stedding.app/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleVersion</key><string>100.1</string>
<key>LSMinimumSystemVersion</key><string>12.0</string>
<key>SUPublicEDKey</key><string>PUBKEY=</string>
</dict></plist>
EOF
export CHROMIUM_SRC="$WORK/chromium/src"
mkdir -p "$CHROMIUM_SRC/build/apple"
printf 'def _SteddingBundleVersion(version):\n    return "100.1"\n' \
  > "$CHROMIUM_SRC/build/apple/tweak_info_plist.py"
stub gh <<EOF
[ "\$1 \$2" = "release download" ] && cat "$dmg.sha256"
EOF
stub curl <<EOF
while [ \$# -gt 0 ]; do [ "\$1" = -o ] && cp "$dmg" "\$2"; shift; done
EOF
stub hdiutil <<EOF
case "\$1" in
  attach) while [ \$# -gt 0 ]; do [ "\$1" = -mountpoint ] && cp -R "$WORK/app/Stedding.app" "\$2/"; shift; done ;;
  detach) for a in "\$@"; do [ -d "\$a/Stedding.app" ] && rm -rf "\$a/Stedding.app"; done ;;
esac
exit 0
EOF
stage_notes
before="$(git -C "$repo" rev-parse HEAD)"
capture "$WORK/offer.out" "$repo/tooling/publish-appcast"
[ "$RC" -eq 0 ] || fail "the offer exited $RC: $(grep -E 'MISSING|xx' "$WORK/offer.out" | head -3 | paste -sd' ' -)"
only_the_feed "the offer" "$before"
finish
