#!/usr/bin/env bash
# tooling/acceptance/mac/run-mac.sh [app] links the app into a stand-in checkout for
# tooling/drive. A relative path made a link that resolves against the stand-in's folder,
# so it dangled and the run died saying it found no app. The path is made absolute first.
# tooling/drive, the profile seeder, ioreg and sleep are stubs: nothing is launched and no
# input is sent.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
here="$repo/tooling/acceptance/mac"
mkdir -p "$here/templates" "$here/pages"
cp "$TOOLING/acceptance/mac/run-mac.sh" "$here/"
printf 'wait 1\n' > "$here/templates/10-setup.steps"
cat > "$here/seed-profile.py" <<'EOF2'
import os, sys
os.makedirs(os.path.join(sys.argv[1], "Default"), exist_ok=True)
EOF2
cat > "$repo/tooling/drive" <<EOF2
#!/usr/bin/env bash
if [ -d "\$CHROMIUM_SRC/out/release/Stedding.app" ]; then
  echo "app found" >> "$WORK/drive.log"
else
  echo "no app in \$CHROMIUM_SRC/out/release" >> "$WORK/drive.log"
fi
EOF2
chmod +x "$repo/tooling/drive"
stub ioreg <<'EOF2'
printf '  |   "HIDIdleTime" = 900000000000\n'
EOF2
stub sleep <<'EOF2'
exit 0
EOF2
mkdir -p "$WORK/apps/Stedding.app/Contents"

# shellcheck disable=SC2016  # expanded by the inner bash
capture "$WORK/out" "$TEST_BASH" -c 'cd "$1" || exit 1; shift; exec "$@"' _ "$WORK" \
  env STEDDING_REPO="$repo" RUN_DIR="$WORK/run" "$TEST_BASH" "$here/run-mac.sh" layout apps/Stedding.app
[ "$RC" -eq 0 ] || fail "run-mac.sh layout with a relative app: exit $RC: $(tail -1 "$WORK/out")"
has "$WORK/drive.log" '^app found$' || fail "tooling/drive found no app: $(cat "$WORK/drive.log" 2>/dev/null)"

finish
