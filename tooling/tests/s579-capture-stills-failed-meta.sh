#!/usr/bin/env bash
# tooling/readme/capture-stills.sh's shoot deletes a still's old picture before it takes it
# again, and must delete its old metadata too: a failed capture writes none, and
# captures.tsv, built from every metadata file there, listed the earlier run's row (its
# app version and date) for a still whose picture was gone. The function is run alone,
# with capture-state a stub that fails.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

sed -n '/^shoot() {$/,/^}$/p' "$TOOLING/readme/capture-stills.sh" > "$WORK/shoot.sh"
[ -s "$WORK/shoot.sh" ] || { fail "no shoot function in capture-stills.sh"; finish; }
mkdir -p "$WORK/root/tooling" "$WORK/raw" "$WORK/out" "$WORK/meta" "$WORK/logs"
printf '#!/usr/bin/env bash\nexit 1\n' > "$WORK/root/tooling/capture-state"
chmod +x "$WORK/root/tooling/capture-state"
printf 'hero\thero.png\t0.7.8\t2026-12-01T00:00:00Z\tdemo\t\n' > "$WORK/meta/hero.tsv"
: > "$WORK/out/hero.png"

# shellcheck disable=SC2016  # expanded by the inner bash
capture "$WORK/run.out" "$TEST_BASH" -c '
log() { :; }; warn() { echo "$*"; }; remove_ours() { :; }
STEDDING_ROOT="$1/root" RAW="$1/raw" OUT="$1/out" META="$1/meta" LOGS="$1/logs"
BUILD=release SETTLE="" PROFILE="" KEEP_PROFILES=0 FAILED=""
. "$1/shoot.sh"
shoot hero demo
echo "failed:$FAILED"' _ "$WORK"
has "$WORK/run.out" '^failed: hero$' || fail "the capture did not fail as the stub does: $(tail -1 "$WORK/run.out")"
[ ! -e "$WORK/meta/hero.tsv" ] || fail "the earlier run's metadata stayed for a still not taken"
[ ! -e "$WORK/out/hero.png" ] || fail "the earlier run's picture stayed"

finish
