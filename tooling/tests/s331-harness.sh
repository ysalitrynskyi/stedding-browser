#!/usr/bin/env bash
# tooling/measure/harness.py measures a release against the one before it (S-331): startup,
# memory with ten tabs and idle CPU, on macOS, Windows and Linux, and `compare` marks a
# release slower or larger than the one before it by more than the threshold. Before, it
# ran on macOS only, measured no idle CPU and compared nothing. A stand-in browser here
# paints the probe page, starts a child process and holds the memory and the CPU it is
# told to; Windows is proved on the PC with a real build (docs/perf/README.md).
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

case "$(uname -s)" in
  Darwin|Linux) ;;
  *) echo "pass (the stand-in browser is a script; Windows is proved on the PC)"; exit 0 ;;
esac
command -v python3 >/dev/null 2>&1 || { fail "no python3"; finish; }

measure="$WORK/measure"
mkdir -p "$measure"
cp "$TOOLING/measure/harness.py" "$TOOLING/measure/sites.txt" "$TOOLING/measure/sites-local.txt" "$measure/"
cp -R "$TOOLING/measure/local-sites" "$measure/"

# The stand-in: FAKE_MB megabytes held, FAKE_BUSY=1 a child spinning about half a core.
cat > "$WORK/fake-browser" <<'PY'
#!/usr/bin/env python3
import os, signal, subprocess, sys, time, urllib.request
if "--version" in sys.argv:
    print("Stand-in 1.2.3.4")
    sys.exit(0)
with open(os.environ["FAKE_LOG"], "a") as log:
    log.write(" ".join(sys.argv[1:]) + "\n")
spin = "import time\nwhile True:\n    t = time.time()\n    while time.time() - t < 0.05: pass\n    time.sleep(0.05)\n"
child = subprocess.Popen([sys.executable, "-c",
                          spin if os.environ.get("FAKE_BUSY") == "1" else "import time; time.sleep(3600)"])
def leave(*_):
    child.kill()
    sys.exit(0)
signal.signal(signal.SIGTERM, leave)
held = bytearray(b"x") * (int(os.environ.get("FAKE_MB", "20")) << 20)
for url in [a for a in sys.argv[1:] if a.startswith("http://")]:
    try:
        urllib.request.urlopen(url, timeout=5).read()
        if url.endswith("/start"):
            urllib.request.urlopen(urllib.request.Request(url[:-len("/start")] + "/painted",
                                                          data=b"1"), timeout=5).read()
    except OSError:
        pass
while True:
    time.sleep(1)
PY
chmod +x "$WORK/fake-browser"
if [ "$(uname -s)" = Darwin ]; then
  app="$WORK/Stand-in.app"
  mkdir -p "$app/Contents/MacOS"
  cp "$WORK/fake-browser" "$app/Contents/MacOS/stand-in"
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>CFBundleExecutable</key><string>stand-in</string><key>CFBundleShortVersionString</key><string>1.2.3.4</string></dict></plist>\n' \
    > "$app/Contents/Info.plist"
else
  app="$WORK/stand-in"
  mkdir -p "$app"
  cp "$WORK/fake-browser" "$app/stedding"
fi
export FAKE_LOG="$WORK/argv.log" STEDDING_MEASURE_LOAD_S=1 STEDDING_MEASURE_IDLE_S=2

# measure NAME WHAT [env...]: one short run of WHAT (all, memory).
measure() {
  local name="$1" what="$2"
  shift 2
  capture "$WORK/$name.out" env "$@" python3 "$measure/harness.py" "$what" --sites local --runs 2 \
    --app "$app" --out "$WORK/$name.json"
  [ "$RC" -eq 0 ] || fail "the $name run exited $RC: $(tail -3 "$WORK/$name.out" | tr '\n' ' ')"
}
measure before all FAKE_MB=20
[ -f "$WORK/before.json" ] || { fail "no results written"; finish; }
field() {
  python3 -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d = d[k] if isinstance(d, dict) else None
print(d)' "$WORK/$1.json" "$2" 2>/dev/null || echo none
}
for m in startup_cold startup_warm memory_10_tabs idle_cpu_10_tabs; do
  [ "$(field before "measurements.$m.runs")" = 2 ] || fail "$m: not two runs: $(field before "measurements.$m")"
done
[ "$(field before measurements.memory_10_tabs.processes_median)" -ge 2 ] 2>/dev/null ||
  fail "the memory run did not count the stand-in's child"
python3 -c 'import json,sys; m=json.load(open(sys.argv[1]))["measurements"]["memory_10_tabs"]["median"]; sys.exit(0 if 20 <= m < 400 else 1)' \
  "$WORK/before.json" || fail "the memory median is not the stand-in's: $(field before measurements.memory_10_tabs.median)"
[ "$(field before environment.app_version)" = 1.2.3.4 ] || fail "the version is not read: $(field before environment.app_version)"
[ "$(field before environment.idle_seconds)" = 2.0 ] || fail "the idle wait is not recorded"
grep -q -- '--no-first-run' "$WORK/argv.log" || fail "the browser was started without --no-first-run"
grep -q -- '--restore-last-session' "$WORK/argv.log" || fail "the warm runs did not restore the session"

# A later build holding 200 MB more and spinning in the idle minute: compare marks both.
measure after memory FAKE_MB=220 FAKE_BUSY=1
capture "$WORK/compare.out" python3 "$measure/harness.py" compare "$WORK/before.json" "$WORK/after.json"
[ "$RC" -eq 1 ] || fail "compare of a larger, busier build exited $RC, not 1: $(cat "$WORK/compare.out")"
has "$WORK/compare.out" '^\| Memory, ten tabs after the idle wait \| .* over 10%' || fail "compare does not mark the memory"
has "$WORK/compare.out" '^\| Idle CPU, ten tabs \| .* over 10%' || fail "compare does not mark the idle CPU"
capture "$WORK/same.out" python3 "$measure/harness.py" compare "$WORK/before.json" "$WORK/before.json"
[ "$RC" -eq 0 ] || fail "compare of a run with itself exited $RC: $(cat "$WORK/same.out")"
# A median over the threshold with the runs' samples overlapping is the noise of two runs
# of one build, as the PC measured idle CPU 13% apart on 2026-12-10: marked, not counted.
python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); m=d["measurements"]["memory_10_tabs"]
m["median"]*=1.2; m["min"]=m["max"]*0.99; m["max"]*=1.3; json.dump(d, open(sys.argv[2], "w"))' \
  "$WORK/before.json" "$WORK/noisy.json"
capture "$WORK/noisy.out" python3 "$measure/harness.py" compare "$WORK/before.json" "$WORK/noisy.json"
[ "$RC" -eq 0 ] || fail "compare counted a change within the runs' spread: exit $RC"
has "$WORK/noisy.out" "^\| Memory, ten tabs after the idle wait \| .*within the runs' spread" ||
  fail "compare does not say the change is within the runs' spread: $(cat "$WORK/noisy.out")"
# Two runs on different machines, or with different waits, are not compared.
python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); d["environment"]["machine"]="another"; json.dump(d, open(sys.argv[2], "w"))' \
  "$WORK/after.json" "$WORK/elsewhere.json"
capture "$WORK/elsewhere.out" python3 "$measure/harness.py" compare "$WORK/before.json" "$WORK/elsewhere.json"
[ "$RC" -eq 2 ] || fail "compare across machines exited $RC, not 2"
has "$WORK/elsewhere.out" 'not comparable: machine' || fail "compare does not say why"
finish
