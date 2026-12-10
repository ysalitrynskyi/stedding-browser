#!/usr/bin/env bash
# tooling/verify-build: its full-screen PASS meant only that the process was alive after
# 12 seconds, and an AV1 FAIL did not fail the run while VP9 passed. Now the full-screen
# page reports whether it is full screen and drawing, and every codec counts. Run on a
# fake app whose "browser" posts what a page would.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

app="$WORK/Fake.app"
mkdir -p "$app/Contents/MacOS"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>Fake</string>
  <key>CFBundleShortVersionString</key><string>0.0.1</string>
</dict>
</plist>
PLIST
# The browser: posts $FAKE_DIR/results.json for the probe page and, when it exists,
# $FAKE_DIR/fullscreen.json for the full-screen page, then stays up until stopped.
cat > "$app/Contents/MacOS/Fake" <<'PYX'
#!/usr/bin/env python3
import os, sys, time, urllib.request
url = sys.argv[-1]
work = os.environ["FAKE_DIR"]
def post(path, name):
    if not os.path.exists(os.path.join(work, name)):
        return
    data = open(os.path.join(work, name), "rb").read()
    host = url.split("/")[2]
    request = urllib.request.Request(f"http://{host}{path}", data=data, method="POST")
    urllib.request.urlopen(request, timeout=10).read()
if url.startswith("http://") and ".probe-generated" in url:
    post("/results", "results.json")
elif url.startswith("http://") and url.endswith("/fullscreen.html"):
    post("/fullscreen", "fullscreen.json")
time.sleep(60)
PYX
chmod +x "$app/Contents/MacOS/Fake"
export FAKE_DIR="$WORK"

# results AV1: what the probe page reports, with AV1 decoded or not.
results() {
  local av1='{"played": true, "decoded": true, "size": [16, 16], "duration": 1}'
  [ "$1" = yes ] || av1='{"played": false, "reason": "MediaError 4: unsupported"}'
  cat > "$WORK/results.json" <<JSON
{"userAgent": "fake",
 "webgl1": {"supported": true, "rendered": true, "renderer": "fake"},
 "webgl2": {"supported": true, "rendered": true, "renderer": "fake"},
 "codecs": {"mp4; av1": "probably"},
 "media": {"vp9": {"played": true, "decoded": true, "size": [16, 16], "duration": 1},
           "av1": $av1,
           "h264_aac": {"played": true, "decoded": true, "size": [16, 16], "duration": 1}},
 "network": {"skipped": true}}
JSON
}
full_screen() {
  printf '{"displayMode": %s, "element": false, "inner": [%s], "screen": [1920, 1080], "frames": 600, "visible": "visible"}\n' \
    "$1" "$2" > "$WORK/fullscreen.json"
}

# Alive, every codec decoding, and the page not full screen: FAIL.
results yes
full_screen false '1200, 800'
capture "$WORK/windowed.out" python3 "$TOOLING/verify-build" --app "$app" --offline
[ "$RC" -ne 0 ] || fail "verify-build passed a browser whose page was never full screen"
has "$WORK/windowed.out" 'FAIL.*full screen' || fail "no full-screen FAIL line for a page that was not full screen"

# Full screen, and AV1 failing while VP9 decodes: FAIL.
results no
full_screen true '1920, 1080'
capture "$WORK/av1.out" python3 "$TOOLING/verify-build" --app "$app" --offline
[ "$RC" -ne 0 ] || fail "verify-build passed a build that did not decode AV1"
has "$WORK/av1.out" 'FAIL.*AV1' || fail "no AV1 FAIL line"

# Everything as it should be: PASS, the full-screen line from the page's report.
results yes
full_screen true '1920, 1080'
capture "$WORK/good.out" python3 "$TOOLING/verify-build" --app "$app" --offline
[ "$RC" -eq 0 ] || fail "verify-build failed a good build: $(grep FAIL "$WORK/good.out" | head -2)"
has "$WORK/good.out" 'PASS.*full screen.*page reports' || fail "the full-screen PASS does not come from the page's report"

# The page never reports (a browser that does not load it, or stops): FAIL.
rm -f "$WORK/fullscreen.json"
results yes
export STEDDING_VERIFY_LAUNCH_TIMEOUT_S=3
capture "$WORK/silent.out" python3 "$TOOLING/verify-build" --app "$app" --offline
[ "$RC" -ne 0 ] || fail "verify-build passed a full-screen page that never reported"
finish
