#!/usr/bin/env bash
# tooling/appcast.py keeps the newest five items of each architecture, and counted the
# beta channel's items among them: five betas after a stable release left no stable item
# in the feed, and a copy with betas off below the latest stable (or on a macOS the
# newest no longer supports) was offered nothing until the next stable release (BACKLOG
# S-579, the 2026-11-22 review's unread chunk T01). Each channel keeps its own five.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

mkdir -p "$WORK/tooling"
cp "$TOOLING/appcast.py" "$WORK/tooling/"
write() {  # <feed> <version> [more arguments, the last --bundle-version winning]
  local feed="$1" version="$2"
  shift 2
  python3 -I "$WORK/tooling/appcast.py" write --feed "$feed" --repo test/stedding \
    --version "$version" --minimum-system 12.0 --length 1 \
    --signature AAAA --date 'Thu, 10 Dec 2026 00:00:00 +0000' --bundle-version 100.1 "$@" ||
    fail "appcast.py write $version failed"
}
listed() { python3 -I "$WORK/tooling/appcast.py" check --feed "$1" | awk '{print $1}' | tr '\n' ' '; }

for v in 0.7.3 0.7.4 0.7.5 0.7.6 0.7.8 0.7.9-beta.1 0.7.9-beta.2 0.7.9-beta.3 0.7.9-beta.4 \
         0.7.9-beta.5; do
  write "$WORK/mac.xml" "$v"
  write "$WORK/win.xml" "$v" --platform windows --bundle-version 150.700.1.999
done
for feed in mac win; do
  got="$(listed "$WORK/$feed.xml")"
  case " $got" in
    *" 0.7.8 "*) ;;
    *) fail "$feed feed after five betas has no 0.7.8: $got" ;;
  esac
  case " $got" in
    *" 0.7.3 "*) ;;
    *) fail "$feed feed after five betas dropped 0.7.3, one of its five stable items: $got" ;;
  esac
done

# Still five of each: a sixth beta and a sixth stable push out the oldest of their own.
write "$WORK/mac.xml" 0.7.9-beta.6
write "$WORK/mac.xml" 0.7.9
got="$(listed "$WORK/mac.xml")"
case " $got" in *" 0.7.9-beta.1 "*) fail "a sixth beta kept the oldest: $got" ;; esac
case " $got" in *" 0.7.3 "*) fail "a sixth stable kept the oldest: $got" ;; esac
case " $got" in
  *" 0.7.9 "*" 0.7.4 "*) ;;
  *) fail "the five stable items are not 0.7.9 to 0.7.4: $got" ;;
esac
finish
