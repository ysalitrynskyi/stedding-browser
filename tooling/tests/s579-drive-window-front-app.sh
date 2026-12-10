#!/usr/bin/env bash
# tooling/drive-window.py sends keys only while the browser it drives is the frontmost app,
# and reads which app that is each time it asks. It read NSWorkspace's frontmost app, which
# changes only while a run loop runs, and the script runs none: after its first read it went
# on naming the browser while another app was in front, and keys went to that app. Here
# LaunchServices (a stub lsappinfo) names another app while NSWorkspace still names the
# browser; then the browser's own child. lsappinfo prints the pid one way before macOS 27
# and another on it; both are read.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub lsappinfo <<STUB
case "\$1" in
  front) echo 'ASN:0x0-0x2d02d:' ;;
  info) printf "\$(cat "$WORK/format")\n" "\$(cat "$WORK/front")" ;;
esac
STUB

keys_with_front() {
  printf '%s\n' "$1" > "$WORK/front"
  capture "$WORK/out" python3 -c '
import importlib.util, sys
spec = importlib.util.spec_from_file_location("drive_window", sys.argv[1])
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class App:
    def processIdentifier(self):
        return 100


class Workspace:
    """NSWorkspace as the script saw it: the browser, read once and never again."""

    @staticmethod
    def sharedWorkspace():
        return Workspace()

    def frontmostApplication(self):
        return App()


driver = object.__new__(module.Driver)
driver.pid = 100
driver.workspace = Workspace
driver.windows_for_pid = lambda pid: [{"kCGWindowIsOnscreen": True}]
driver.pids_in_tree = lambda pid: {100, 101}
driver.require_keys()
print("keys sent")' "$TOOLING/drive-window.py"
}

for format in '"pid"=%s' '    pid = %s !cgsConnection !signalled type=[ NULL ]'; do
  printf '%s\n' "$format" > "$WORK/format"
  keys_with_front 200
  [ "$RC" -ne 0 ] || fail "'$format': keys went out while another app (pid 200) was in front"
  has "$WORK/out" "frontmost pid 200 is not 100" ||
    fail "'$format': the refusal does not name the app in front: $(tail -1 "$WORK/out")"

  keys_with_front 101
  if [ "$RC" -ne 0 ] || ! has "$WORK/out" "keys sent"; then
    fail "'$format': keys refused while the browser's own child was in front: $(tail -1 "$WORK/out")"
  fi
done

finish
