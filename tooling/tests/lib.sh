#!/usr/bin/env bash
# Shared by the tests in tooling/tests/. Sourced, never executed.
#
# Each test makes a scratch folder under $TMPDIR with its own git repositories, copies
# the scripts it tests into a scratch copy of this repository, puts stubs for what they
# call (gh, gclient, curl, powershell.exe, ...) first on PATH, runs the real script and
# says FAIL for each thing that went wrong. Nothing here reaches the network, a real
# checkout, this repository's own files or the person's git and gh configuration.
#
#   STEDDING_TEST_TOOLING  the tooling/ folder whose scripts are tested (default: this
#                          repository's); an older commit's shows a test failing on the
#                          script before its fix:
#                            git archive HEAD tooling | tar -x -C <dir>
#                            STEDDING_TEST_TOOLING=<dir>/tooling tooling/tests/run
#   STEDDING_TEST_BASH     the bash that runs the scripts under test (default: the first
#                          on PATH); /bin/bash on the Mac is bash 3.2
set -euo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLING="$(cd "${STEDDING_TEST_TOOLING:-$TESTS_DIR/..}" && pwd)"
TEST_BASH="$(command -v "${STEDDING_TEST_BASH:-bash}")"
REAL_GIT="$(command -v git)"
export REAL_GIT

# Nothing from the caller's environment steers the scripts under test.
unset STEDDING_ROOT CHROMIUM_ROOT CHROMIUM_SRC DEPOT_TOOLS_DIR GIT_CACHE_PATH \
  STEDDING_CHROMIUM_SRC STEDDING_DEPOT_TOOLS STEDDING_VPYTHON_ROOT STEDDING_OWNER_VERSION \
  STEDDING_MIN_FREE_GB STEDDING_SYNC_MIN_FREE_GB STEDDING_BUILD_BUDGET_MIN \
  STEDDING_METAL_TOOLCHAIN_DIR GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE

WORK="$(mktemp -d "${TMPDIR:-/tmp}/stedding-test.XXXXXX")"
WORK="$(cd "$WORK" && pwd -P)"
trap 'rm -rf "$WORK"' EXIT
STUBS="$WORK/stubs"
mkdir -p "$STUBS" "$WORK/home" "$WORK/tmp"
# `#!/usr/bin/env bash` in every script, the tested ones and their children, finds this one.
ln -s "$TEST_BASH" "$STUBS/bash"
PATH="$STUBS:$PATH"
HOME="$WORK/home"
TMPDIR="$WORK/tmp"
GIT_CONFIG_NOSYSTEM=1
GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid
export PATH HOME TMPDIR GIT_CONFIG_NOSYSTEM GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL \
  GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL
git config --global init.defaultBranch main
git config --global commit.gpgsign false
git config --global advice.detachedHead false

FAILURES=0
fail() { printf 'FAIL: %s\n' "$*"; FAILURES=$((FAILURES + 1)); }
note() { printf '  %s\n' "$*"; }
# Whether a line of standard input matches: tooling/lib.sh's matches, and why not grep -q.
matches() {
  local count
  count="$(grep -c "$@")" || true
  [ "${count:-0}" -gt 0 ]
}
# The test's verdict: every FAIL above it counts.
finish() {
  if [ "$FAILURES" -gt 0 ]; then
    printf '%d failure(s)\n' "$FAILURES"
    exit 1
  fi
  printf 'pass\n'
  exit 0
}

# stub NAME: an executable NAME first on PATH, its body read from stdin.
stub() {
  { printf '#!/usr/bin/env bash\n'; cat; } > "$STUBS/$1"
  chmod +x "$STUBS/$1"
}

# for_python NAME: the stub NAME for a Python script too. Windows' Python starts programs and
# not bash scripts, and would pass over the stub to the real NAME; elsewhere there is nothing to do.
for_python() {
  case "${OSTYPE:-}" in
    msys*|cygwin*)
      printf '@"%s" "%s" %%*\r\n' "$(cygpath -w "$TEST_BASH")" "$(cygpath -w "$STUBS/$1")" > "$STUBS/$1.cmd" ;;
  esac
}

# arm_run TITLE STATUS CONCLUSION [CREATED]: a run of arm.yml as `gh run list --json` gives it,
# for the stub of gh in the tests of tooling/arm-check and of what asks it.
arm_run() {
  printf '{"displayTitle":"%s","status":"%s","conclusion":"%s","createdAt":"%s","databaseId":%s,"url":"https://github.com/test/stedding/actions/runs/%s"}' \
    "$1" "$2" "$3" "${4:-2026-12-01T00:00:00Z}" 77 77
}

# A stub `uname` saying Darwin arm64, for a script that refuses to run off the Mac.
stub_mac_uname() {
  stub uname <<'EOF'
case "${1:-}" in -m) echo arm64 ;; *) echo Darwin ;; esac
EOF
}

# Free space: stubs for the two ways lib.sh's free_gb asks (10 TB either way).
stub_free_space() {
  stub df <<'EOF'
printf 'Filesystem 1024-blocks Used Available Capacity Mounted on\n'
printf '/dev/test 21474836480 1 10737418240 1%% /\n'
EOF
  stub osascript <<'EOF'
echo 10995116277760
EOF
}

# make_repo DIR: an empty git repository with one commit on main.
make_repo() {
  mkdir -p "$1"
  git -C "$1" init -q
  git -C "$1" commit -q --allow-empty -m "start"
}

# install_tooling REPO PATH...: the tested tooling's files at REPO/tooling/PATH.
install_tooling() {
  local repo="$1" path
  shift
  for path in "$@"; do
    [ -f "$TOOLING/$path" ] || { fail "no $path in $TOOLING"; return 1; }
    mkdir -p "$repo/tooling/$(dirname "$path")"
    cp "$TOOLING/$path" "$repo/tooling/$path"
  done
}

# write_pin REPO TAG [COMMIT]: tooling/chromium-version for a made-up pin.
write_pin() {
  local commit="${3:-0000000000000000000000000000000000000000}"
  mkdir -p "$1/tooling"
  cat > "$1/tooling/chromium-version" <<EOF
CHROMIUM_TAG=$2
CHROMIUM_MILESTONE=${2%%.*}
CHROMIUM_COMMIT=$commit
CHROMIUM_CHANNEL=stable
CHROMIUM_PIN_DATE=2026-01-01
EOF
}

# capture OUT CMD...: runs CMD with its stdout and stderr in the file OUT, its exit
# status in RC.
capture() {
  local out="$1"
  shift
  # shellcheck disable=SC2034  # read by the tests that source this file
  RC=0
  # shellcheck disable=SC2034
  "$@" >"$out" 2>&1 || RC=$?
}

# Whether file $1 holds a line matching the extended regex $2.
has() { grep -Eq -- "$2" "$1" 2>/dev/null; }

# make_appcast_repo REPO VERSION...: a scratch copy of this repository for
# tooling/publish-appcast: its origin a GitHub address, VERSION the last version named,
# updates/appcast.xml offering each version (written by the tested appcast.py), and
# Sparkle's tools stubbed (sign_update signs anything as AAAA and verifies everything).
make_appcast_repo() {
  local repo="$1" v
  shift
  make_repo "$repo"
  install_tooling "$repo" lib.sh publish-appcast appcast.py
  write_pin "$repo" 150.0.1.1
  mkdir -p "$WORK/sparkle" "$repo/updates"
  cat > "$repo/tooling/fetch-sparkle" <<EOF
#!/usr/bin/env bash
[ "\${1:-}" = --tools ] && echo "$WORK/sparkle"
exit 0
EOF
  cat > "$WORK/sparkle/sign_update" <<'EOF'
#!/usr/bin/env bash
for a in "$@"; do [ "$a" = -p ] && echo AAAA; done
exit 0
EOF
  cat > "$WORK/sparkle/generate_keys" <<'EOF'
#!/usr/bin/env bash
echo PUBKEY=
EOF
  chmod +x "$repo/tooling/fetch-sparkle" "$WORK/sparkle/sign_update" "$WORK/sparkle/generate_keys"
  for v in "$@"; do
    python3 -I "$repo/tooling/appcast.py" write --feed "$repo/updates/appcast.xml" \
      --repo test/stedding --version "$v" --bundle-version 100.1 --minimum-system 12.0 \
      --length 1 --signature AAAA --date 'Thu, 10 Dec 2026 00:00:00 +0000'
    printf '%s\n' "$v" > "$repo/VERSION"
  done
  git -C "$repo" remote add origin https://github.com/test/stedding
  git -C "$repo" add -A
  git -C "$repo" commit -q -m "a release"
}

# make_sync_fixture REPO TAG: a scratch copy of this repository holding lib.sh and
# sync-chromium, pinned to TAG; an upstream ($WORK/upstream, its bare copy
# $WORK/upstream.git) holding TAG with chrome/browser/work.cc, the branding file
# chrome/app/theme/chromium/BRANDING, a translation and chrome/VERSION, reached through
# Chromium's own address and the git cache's; depot_tools stubs (gclient, git-cache) that
# log to $WORK/calls.log; CHROMIUM_ROOT and DEPOT_TOOLS_DIR exported. Nothing reaches the
# network.
make_sync_fixture() {
  local repo="$1" tag="$2" up="$WORK/upstream" tool
  make_repo "$repo"
  install_tooling "$repo" lib.sh sync-chromium
  make_repo "$up"
  mkdir -p "$up/chrome/browser" "$up/chrome/app/theme/chromium" "$up/chrome/app/resources"
  echo "int main() {}" > "$up/chrome/browser/work.cc"
  echo "PRODUCT_FULLNAME=Chromium" > "$up/chrome/app/theme/chromium/BRANDING"
  echo "<translation>Chromium</translation>" > "$up/chrome/app/resources/chromium_strings_de.xtb"
  echo "MAJOR=100" > "$up/chrome/VERSION"
  git -C "$up" add -A
  git -C "$up" commit -q -m "upstream"
  git -C "$up" tag "$tag"
  git clone -q --bare "$up" "$WORK/upstream.git"
  git config --global url."file://$WORK/upstream.git".insteadOf https://chromium.googlesource.com/chromium/src.git
  write_pin "$repo" "$tag" "$(git -C "$up" rev-parse HEAD)"
  export DEPOT_TOOLS_DIR="$WORK/depot_tools" CHROMIUM_ROOT="$WORK/chromium"
  mkdir -p "$DEPOT_TOOLS_DIR"
  for tool in gclient git-cache; do
    {
      echo '#!/usr/bin/env bash'
      echo "echo \"$tool \$*\" >> \"$WORK/calls.log\""
      echo "[ \"$tool \${1:-}\" = \"git-cache exists\" ] && echo \"$WORK/upstream.git\""
      echo 'exit 0'
    } > "$DEPOT_TOOLS_DIR/$tool"
    chmod +x "$DEPOT_TOOLS_DIR/$tool"
  done
}

# make_gate_repo REPO: a scratch copy of this repository for tooling/win/release-gate.sh,
# off Windows. cygpath leaves paths as they are; powershell.exe plays the PC's scripts:
#   build-until-done.ps1  $WORK/build-<config> says how: "ok" appends SUPERVISOR_EXIT=0 to
#                         out/<config>/supervisor.log and exits 0, "die" exits 1 having
#                         written nothing (a supervisor that died before its finish line)
#   s173-live.ps1         $WORK/part-<part> says how: "ok" writes results.txt with three
#                         passes, "throw" exits 1 having written nothing
#   package-installer.ps1 writes dist/'s installer of that architecture and its checksum,
#                         unless $WORK/package-<arch> says "fail": then exit 1
#   anything else         "nothing left over" (leftovers.ps1) and exit 0
# tooling/dev answers for the suites. The gate's log is $GATE_LOG for version 0.2.1.
make_gate_repo() {
  local repo="$1"
  make_repo "$repo"
  install_tooling "$repo" win/release-gate.sh
  printf '0.2.0\n' > "$repo/VERSION"
  printf '#!/usr/bin/env bash\necho "==> unit: 10 tests"\n' > "$repo/tooling/dev"
  chmod +x "$repo/tooling/dev"
  git -C "$repo" add -A
  git -C "$repo" commit -q -m "tooling"
  export STEDDING_CHROMIUM_SRC="$WORK/chromium/src"
  make_repo "$STEDDING_CHROMIUM_SRC"
  export STEDDING_DEPOT_TOOLS="$WORK/depot_tools" STEDDING_VPYTHON_ROOT="$WORK/vpython"
  export TEMP="$WORK/temp" LOCALAPPDATA="$WORK/local"
  mkdir -p "$TEMP" "$LOCALAPPDATA"
  # shellcheck disable=SC2034  # read by the tests that source this file
  GATE_LOG="$TEMP/stedding-gate/gate-0.2.1.log"
  stub cygpath <<'EOF'
printf '%s\n' "$2"
EOF
  stub sleep <<'EOF'
exit 0
EOF
  # A -Command asks for a file's version resource: $WORK/version-<file name> says it (an
  # empty file: none), else 1.0.0.0, the same for the installer and the installed copy.
  stub powershell.exe <<EOF
script="" config="" src="" part="" command="" arch=x64
while [ \$# -gt 0 ]; do
  case "\$1" in
    -File) script="\$(basename "\$2")"; shift ;;
    -Config) config="\$2"; shift ;;
    -Src) src="\$2"; shift ;;
    -Part) part="\$2"; shift ;;
    -Arch) arch="\$2"; shift ;;
    -Command) command="\$2"; shift ;;
  esac
  shift
done
if [ -n "\$command" ]; then
  path="\$(printf '%s' "\$command" | cut -d"'" -f2)"
  name="\${path##*/}"
  name="\${name##*\\\\}"
  if [ -f "$WORK/version-\$name" ]; then cat "$WORK/version-\$name"; else echo 1.0.0.0; fi
  exit 0
fi
case "\$script" in
  build-until-done.ps1)
    [ "\$(cat "$WORK/build-\$config" 2>/dev/null)" = ok ] || exit 1
    mkdir -p "\$src/out/\$config"
    echo "SUPERVISOR_EXIT=0" >> "\$src/out/\$config/supervisor.log"
    ;;
  s173-live.ps1)
    [ "\$(cat "$WORK/part-\$part" 2>/dev/null)" = ok ] || exit 1
    mkdir -p "$WORK/temp/stedding-s173"
    printf '%s PASS one\n%s PASS two\n%s PASS three\n' "\$part" "\$part" "\$part" \
      > "$WORK/temp/stedding-s173/results.txt"
    ;;
  package-installer.ps1)
    [ "\$(cat "$WORK/package-\$arch" 2>/dev/null)" != fail ] || exit 1
    mkdir -p "$repo/dist"
    echo "an installer" > "$repo/dist/Stedding-0.2.1-win-\$arch.exe"
    echo "new  Stedding-0.2.1-win-\$arch.exe" > "$repo/dist/Stedding-0.2.1-win-\$arch.exe.sha256"
    ;;
  *) echo "nothing left over" ;;
esac
exit 0
EOF
}

# The files commit $2 of repository $1 changed, one per line.
changed_in() { git -C "$1" diff-tree --no-commit-id --name-only -r "$2"; }
