#!/usr/bin/env bash
# A hidden macOS guest for the Mac's on-screen checks: it has its own screen, pointer and
# keyboard, so they run while somebody uses the Mac. What it can and cannot check:
# docs/PLATFORMS.md, "The Mac's own VM".
#
# Usage:
#   vm.sh make                  makes the guest from nothing: about 31 GB to download, 36 GB kept
#   vm.sh start | stop | status
#   vm.sh ssh [command...]      a command in the guest, as its own user
#   vm.sh app PATH              copies a Stedding.app in; `accept` drives it
#   vm.sh tests [OUT_DIR]       copies the browser tests of a build in (default: out/release)
#   vm.sh accept [PART] [DIR]   tooling/acceptance/mac/run-mac.sh in the guest (default: all), its
#                               captures and logs into DIR
#   vm.sh test [FILTER]         tooling/dev test browser in the guest, on the tests `tests` sent;
#                               the whole log comes back to $STEDDING_VM_DIR/browser.log
#
# Everything lives in $STEDDING_VM_DIR (default /Users/Shared/stedding-vm): removing that folder
# removes all of it. No window, sound, shared clipboard, account or password, and nothing of the
# host's is shared with it. Commands go over the guest's own channel (vsock), not the network: a
# VPN or a firewall on the host does not reach them.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

HERE="$(cd "$(dirname "$0")" && pwd -P)"
VM_DIR="${STEDDING_VM_DIR:-/Users/Shared/stedding-vm}"
VM_NAME="${STEDDING_VM_NAME:-stedding}"
TART_VERSION=2.43.0
TART_SHA256=5816bc7d7c292bea1255a0f6a394d3765b07fe776ed899cf8e8de4459a2c1411
TART_TEAM=9M2P8L4D89
IMAGE=ghcr.io/cirruslabs/macos-golden-gate-vanilla:27.0
export TART_HOME="$VM_DIR/home" TART_NO_AUTO_PRUNE=1
TART="$VM_DIR/tool/tart.app/Contents/MacOS/tart"
MOUNT="$VM_DIR/mnt"

usage() { sed -n '6,18p' "$0"; exit 2; }
state() { "$TART" list --source local --format json 2>/dev/null |
  python3 -I -c 'import json,sys; print(next((v["State"] for v in json.load(sys.stdin) if v["Name"]==sys.argv[1]), "none"))' "$VM_NAME"; }

guest() {
  local socket="$TART_HOME/vms/$VM_NAME/vsock-4000.sock"
  ssh -q -i "$VM_DIR/key" -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o ConnectTimeout=10 -o BatchMode=yes -o ProxyCommand="nc -U '$socket'" admin@stedding-vm "$@"
}

start() {
  [ "$(state)" != running ] || { log "running already"; return 0; }
  # sync=none: the guest's saves need not reach the disk at once, as it can be made again.
  nohup "$TART" run "$VM_NAME" --no-graphics --no-audio --no-clipboard --vsock-socket 4000 \
    --root-disk-opts="sync=none,caching=cached" > "$VM_DIR/run.log" 2>&1 < /dev/null &
  local i
  for i in $(seq 1 60); do
    sleep 3
    if guest true 2>/dev/null; then log "up after $((i * 3)) s"; return 0; fi
    [ "$i" -lt 4 ] || [ "$(state)" = running ] || die "the guest stopped: $(tail -3 "$VM_DIR/run.log")"
  done
  die "no answer from the guest in 3 minutes; $VM_DIR/run.log"
}

stop() { [ "$(state)" != running ] || "$TART" stop "$VM_NAME"; }

fetch_tart() {
  [ ! -x "$TART" ] || return 0
  local got
  mkdir -p "$VM_DIR/tool"
  curl -fsSL -o "$VM_DIR/tool/tart.tar.gz" "https://github.com/openai/tart/releases/download/$TART_VERSION/tart.tar.gz"
  got="$(shasum -a 256 "$VM_DIR/tool/tart.tar.gz" | cut -d' ' -f1)"
  [ "$got" = "$TART_SHA256" ] || die "tart.tar.gz has checksum $got, not $TART_SHA256"
  tar -xzf "$VM_DIR/tool/tart.tar.gz" -C "$VM_DIR/tool"
  rm "$VM_DIR/tool/tart.tar.gz"
  codesign --verify --deep --strict -R="anchor apple generic and certificate leaf[subject.OU] = \"$TART_TEAM\"" \
    "$VM_DIR/tool/tart.app" || die "tart.app is not signed by team $TART_TEAM"
}

# The guest's Python: tooling/drive needs PyObjC, and the image has no Python.
fetch_python() {
  [ ! -x "$VM_DIR/py/bin/python3" ] || return 0
  command -v uv >/dev/null || die "uv is needed to fetch the guest's Python (https://docs.astral.sh/uv/)"
  local made
  uv python install --quiet --no-bin --install-dir "$VM_DIR/py-download" 3.12
  made="$(find "$VM_DIR/py-download" -maxdepth 1 -type d -name 'cpython-3.12*' | sed -n 1p)"
  [ -n "$made" ] || die "uv left no Python in $VM_DIR/py-download"
  uv pip install --quiet --python "$made/bin/python3" --break-system-packages \
    pyobjc-framework-Quartz pyobjc-framework-Cocoa pyobjc-framework-ApplicationServices pillow
  mv "$made" "$VM_DIR/py"
  rm -r "$VM_DIR/py-download"
}

detach() {
  ! mount | matches -F " $MOUNT " || diskutil unmount "$MOUNT" >/dev/null || true
  [ -z "${disk:-}" ] || diskutil eject "$disk" >/dev/null || true
}

# With the guest off, on its own disk: the key, the channel's helper, Python, and the permission
# for commands that come over ssh to record the guest's screen and use its pointer and keyboard.
prepare() {
  [ "$(state)" = stopped ] || die "the guest must be off for this"
  local volume="" v home list client=/usr/libexec/sshd-keygen-wrapper service
  disk="$(diskutil image attach --noMount "$TART_HOME/vms/$VM_NAME/disk.img" | awk '/GUID_partition/ {print $1}')"
  [ -n "$disk" ] || die "the guest's disk did not attach"
  trap detach EXIT
  sleep 2
  for v in $(diskutil list | awk '/APFS Volume Data / {print $NF}'); do
    ! diskutil info "$v" | matches -E "APFS Physical Store: +${disk#/dev/}s" || volume="$v"
  done
  [ -n "$volume" ] || die "no Data volume on the guest's disk"
  mkdir -p "$MOUNT"
  # `owners`: the files must belong to the guest's user, 501, as this Mac's first user is.
  [ "$(id -u)" = 501 ] || die "run this as the Mac's first user (uid 501), who shares the guest user's number"
  diskutil mount nobrowse -mountOptions owners -mountPoint "$MOUNT" "$volume" >/dev/null
  home="$MOUNT/Users/admin"
  mkdir -p "$home/st" "$home/Library/LaunchAgents"
  cat "$VM_DIR/key.pub" > "$home/.ssh/authorized_keys"
  chmod 600 "$home/.ssh/authorized_keys"
  ditto "$VM_DIR/py" "$home/st/py"
  # The driver asks git for nothing it needs here, and the image's git only offers to install Xcode.
  printf '#!/bin/bash\nexit 1\n' > "$home/st/py/bin/git"
  chmod +x "$home/st/py/bin/git"
  cp "$HERE/guest/vsockd.py" "$home/st/"
  cp "$HERE/guest/dev.stedding.vsock.plist" "$home/Library/LaunchAgents/"
  # DEPOT_TOOLS_DIR: tooling/dev asks for the folder; nothing is built in the guest.
  # shellcheck disable=SC2016 # $HOME and $PATH are the guest's
  printf 'export PATH="$HOME/st/py/bin:$PATH" CHROMIUM_SRC="$HOME/st/src" DEPOT_TOOLS_DIR="$HOME/st"\n' |
    tee "$home/.zprofile" > "$home/.bash_profile"
  list="$MOUNT/Library/Application Support/com.apple.TCC/TCC.db"
  [ -f "$list" ] || die "the guest has no permission list yet: start it once, stop it, and run make again"
  for service in ScreenCapture Accessibility PostEvent ListenEvent; do
    sqlite3 "$list" "insert or replace into access (service, client, client_type, auth_value, auth_reason,
        auth_version, csreq, indirect_object_identifier_type, indirect_object_identifier, flags)
      select 'kTCCService$service', client, 1, 2, 4, 1, csreq, 0, 'UNUSED', 0 from access
      where service = 'kTCCServiceSystemPolicyAllFiles' and client = '$client';"
  done
  [ "$(sqlite3 "$list" "select count(*) from access where client = '$client' and auth_value = 2")" -ge 5 ] ||
    die "the guest's permission list did not take the entries"
  detach
  trap - EXIT
}

make_guest() {
  [ "$(uname -sm)" = "Darwin arm64" ] || die "this needs a Mac with Apple silicon"
  mkdir -p "$TART_HOME"
  chmod 700 "$VM_DIR"
  fetch_tart
  fetch_python
  [ -f "$VM_DIR/key" ] || ssh-keygen -q -t ed25519 -N '' -C stedding-vm -f "$VM_DIR/key"
  if [ "$(state)" = none ]; then
    if ! "$TART" list --source oci --quiet 2>/dev/null | matches -xF "$IMAGE"; then
      [ "$(free_gb "$VM_DIR")" -ge 80 ] || die "80 GB of free disk are needed: 36 GB stay in use"
      "$TART" pull "$IMAGE"
    fi
    "$TART" clone "$IMAGE" "$VM_NAME"
    "$TART" set "$VM_NAME" --cpu 4 --memory 8192 --display 3456x2234px@144
    # Its first start makes the permission list that `prepare` writes to.
    nohup "$TART" run "$VM_NAME" --no-graphics --no-audio --no-clipboard > "$VM_DIR/run.log" 2>&1 < /dev/null &
    sleep 60
    stop
  fi
  stop
  prepare
  start
  # shellcheck disable=SC2016 # $k is the guest's
  guest 'sudo -n mdutil -a -i off >/dev/null 2>&1
    for k in AutomaticCheckEnabled AutomaticDownload; do
      sudo -n defaults write /Library/Preferences/com.apple.SoftwareUpdate $k -bool false; done
    defaults write com.apple.dock autohide -bool true
    defaults write com.apple.dock autohide-delay -float 1000; killall Dock; sleep 3; true'
  ready
}

ready() { guest 'cat > ~/st/ready.py; cd ~/st && py/bin/python3 -I ready.py' < "$HERE/guest/ready.py"; }

send_app() {
  [ -d "$1/Contents/MacOS" ] || die "no app at $1"
  guest 'rm -rf ~/st/app && mkdir -p ~/st/app'
  # As a stream: a folder shared with the guest loses the links inside a bundle.
  tar -C "$(dirname "$1")" -cf - "$(basename "$1")" | guest 'tar -xf - -C ~/st/app'
  # A build straight from the tree is not signed as a bundle, here or there.
  if codesign --verify --deep --strict "$1" 2>/dev/null; then
    guest 'codesign --verify --deep --strict ~/st/app/*.app' || die "the copy in the guest does not verify"
  fi
}

send_tests() {
  local out="${1:-$CHROMIUM_SRC/out/release}"
  [ -f "$out/stedding_browser_tests.runtime_deps" ] || die "no stedding_browser_tests in $out"
  guest 'rm -rf ~/st/src && mkdir -p ~/st/src/out'
  python3 -I - "$CHROMIUM_SRC" "$out" > "$VM_DIR/tests.list" <<'PY'
import os, sys
root, out = map(os.path.realpath, sys.argv[1:])
# The pages the tests load, which the build's list leaves out: without them every load ends in a 404.
found = {path for path in ("chrome/test/data", "components/test/data", "content/test/data", "net/data", "google_apis/test")
         if os.path.isdir(os.path.join(root, path))}
for line in open(os.path.join(out, "stedding_browser_tests.runtime_deps")):
    path = os.path.normpath(os.path.join(out, line.strip()))
    # The two that only upload results are 1.3 GB, and no test reads them.
    if os.path.lexists(path) and not any(part in path for part in ("/skia_goldctl/", "/depot_tools/")):
        found.add(os.path.relpath(path, root))
folders = {path for path in found if os.path.isdir(os.path.join(root, path))}
parents = lambda path: {path[:i] for i, c in enumerate(path) if c == "/"}
print("\n".join(sorted(path for path in found if not parents(path) & folders)))
PY
  tar -C "$CHROMIUM_SRC" -cf - -T "$VM_DIR/tests.list" | guest 'tar -xf - -C ~/st/src'
  [ "$(basename "$out")" = release ] || guest "ln -sfn '$(basename "$out")' ~/st/src/out/release"
}

send_repo() {
  guest 'rm -rf ~/st/repo && mkdir -p ~/st/repo'
  git -C "$STEDDING_ROOT" ls-files -z tooling VERSION | tar -C "$STEDDING_ROOT" --null -T - -cf - | guest 'tar -xf - -C ~/st/repo'
}

accept() {
  local part="${1:-all}" to="${2:-$VM_DIR/accept-$(date +%Y%m%d-%H%M%S)}" rc=0
  send_repo
  ready
  guest "source ~/.bash_profile; rm -rf ~/st/acc; cd ~/st/repo; RUN_DIR=~/st/acc tooling/acceptance/mac/run-mac.sh '$part' ~/st/app/*.app" || rc=$?
  mkdir -p "$to"
  guest 'tar -C ~/st/acc -cf - shots logs steps' | tar -xf - -C "$to"
  log "captures and logs in $to"
  return "$rc"
}

test_browser() {
  local rc=0
  send_repo
  ready
  # Three at a time: on the guest's four processors more tests end in a minute than with four
  # (2026-12-22, 52 and 44). The filter goes in a file: it can be longer than a command line may be.
  printf '%s' "${1:-*}" | guest 'cat > ~/st/filter'
  # shellcheck disable=SC2016 # expanded in the guest
  guest -n 'source ~/.bash_profile; rm -f ~/st/browser.log*; cd ~/st/repo
    export STEDDING_BROWSER_JOBS='"${STEDDING_BROWSER_JOBS:-3}"' STEDDING_TEST_LOG=~/st/browser.log
    tooling/dev test browser "$(cat ~/st/filter)" --no-build' || rc=$?
  guest -n 'cat ~/st/browser.log.stedding_browser_tests' > "$VM_DIR/browser.log" || true
  log "the whole log: $VM_DIR/browser.log"
  return "$rc"
}

command="${1:-}"
[ $# -eq 0 ] || shift
case "$command" in
  make) make_guest ;;
  start) start && ready ;;
  stop) stop ;;
  status) state ;;
  ssh) guest "$@" ;;
  app) [ $# -eq 1 ] || usage; send_app "$1" ;;
  tests) send_tests "$@" ;;
  accept) accept "$@" ;;
  test) test_browser "$@" ;;
  *) usage ;;
esac
