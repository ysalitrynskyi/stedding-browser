#!/usr/bin/env bash
# macOS's own bash is 3.2, where "${a[@]}" of an empty array under `set -u` is an
# unbound variable and ends the script. tooling/build-chromium with no argument (its
# documented release build) died that way, and tooling/publish-side --check with no file
# died half way through its report. Both run here under every bash at hand: the first on
# PATH and, where it is bash 3, /bin/bash.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_free_space
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh build-chromium publish-side
write_pin "$repo" 150.0.1.1
printf '0.2.1\n' > "$repo/VERSION"
git -C "$repo" remote add origin https://github.com/test/stedding
export DEPOT_TOOLS_DIR="$WORK/depot_tools"
export CHROMIUM_ROOT="$WORK/chromium"
mkdir -p "$DEPOT_TOOLS_DIR" "$CHROMIUM_ROOT/src"
stub gh <<'EOF'
exit 1
EOF
echo "notes" > "$WORK/notes.md"

shells="$TEST_BASH"
if [ -x /bin/bash ] && [ "$(/bin/bash -c 'echo ${BASH_VERSINFO[0]}')" = 3 ] && [ "$TEST_BASH" != /bin/bash ]; then
  shells="$shells /bin/bash"
fi
for sh in $shells; do
  # shellcheck disable=SC2016  # the version of the bash asked, not this one's
  version="$("$sh" -c 'echo $BASH_VERSION')"
  # No argument: the release build, whose args file this scratch copy does not have.
  capture "$WORK/build.out" "$sh" "$repo/tooling/build-chromium"
  has "$WORK/build.out" 'unbound variable' &&
    fail "bash $version: build-chromium: $(grep 'unbound variable' "$WORK/build.out" | head -1)"
  has "$WORK/build.out" "no gn args for config 'release'" ||
    fail "bash $version: build-chromium with no argument did not reach the release config"
  # No file to publish: reported, and the report goes on to the next check.
  capture "$WORK/side.out" "$sh" "$repo/tooling/publish-side" linux 0.2.1 --notes "$WORK/notes.md" --check
  has "$WORK/side.out" 'unbound variable' &&
    fail "bash $version: publish-side: $(grep 'unbound variable' "$WORK/side.out" | head -1)"
  has "$WORK/side.out" 'MISSING: no file to publish' || fail "bash $version: publish-side did not report the missing file"
  has "$WORK/side.out" 'MISSING: gh auth login' || fail "bash $version: publish-side stopped before the gh check"
done
finish
