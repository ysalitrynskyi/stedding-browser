#!/usr/bin/env bash
# tooling/fetch-sparkle --tools installs Sparkle first when it is not in place, and stops
# when a step of that install fails. It ran the install in an || list, where errexit is
# off: a failed copy went unnoticed, the stamp that says Sparkle is in place was written,
# and --tools printed the tools' folder with exit 0. Here `ditto` fails; the archive is a
# stand-in whose digest a stub shasum reports as the pinned one.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh fetch-sparkle
write_pin "$repo" 150.0.1.1
export CHROMIUM_ROOT="$WORK/chromium" STEDDING_CACHE_DIR="$WORK/cache"
mkdir -p "$CHROMIUM_ROOT/src"

version="$(sed -n 's/^SPARKLE_VERSION="\(.*\)"$/\1/p' "$repo/tooling/fetch-sparkle")"
digest="$(sed -n 's/^SPARKLE_SHA256="\(.*\)"$/\1/p' "$repo/tooling/fetch-sparkle")"
stage="$WORK/stage"
mkdir -p "$stage/Sparkle.framework/Versions/B" "$stage/bin"
: > "$stage/LICENSE"
printf '#!/bin/sh\n' > "$stage/bin/sign_update"
chmod +x "$stage/bin/sign_update"
mkdir -p "$STEDDING_CACHE_DIR/sparkle/$version"
tar -cJf "$STEDDING_CACHE_DIR/sparkle/$version/Sparkle-$version.tar.xz" -C "$stage" .
stub shasum <<EOF2
printf '%s  %s\n' "$digest" "\${3:-x}"
EOF2
stub ditto <<'EOF2'
exit 1
EOF2

capture "$WORK/out" "$repo/tooling/fetch-sparkle" --tools
[ "$RC" -ne 0 ] || fail "--tools went on after a failed copy: exit 0, printed $(tail -1 "$WORK/out")"
[ ! -f "$CHROMIUM_ROOT/src/third_party/stedding_sparkle/.stedding-sparkle" ] ||
  fail "the stamp says Sparkle is in place after a failed copy"

# With the copy working, --tools installs and prints the tools' folder. `ditto` is the
# Mac's own; elsewhere (CI runs on Linux) a stand-in copies the folder the same way.
stub ditto <<'EOF2'
mkdir -p "$2" && cp -R "$1/." "$2/"
EOF2
capture "$WORK/out" "$repo/tooling/fetch-sparkle" --tools
[ "$RC" -eq 0 ] || fail "--tools with a working copy: exit $RC: $(tail -1 "$WORK/out")"
[ "$(tail -1 "$WORK/out")" = "$STEDDING_CACHE_DIR/sparkle/$version/bin" ] ||
  fail "--tools printed $(tail -1 "$WORK/out")"
[ -f "$CHROMIUM_ROOT/src/third_party/stedding_sparkle/.stedding-sparkle" ] ||
  fail "no stamp after an install that worked"

finish
