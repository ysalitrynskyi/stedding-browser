#!/usr/bin/env bash
# tooling/readme/common.sh's remove_ours deleted a run's browser profile with one plain rm -rf.
# A helper process can still be writing into it as the browser quits (GPUCache, Network), the
# rm then fails, and under set -e that ended the run and every still after it (BACKLOG S-579,
# the 2026-11-22 review's T06-06). It tries again once, and a folder that will not go is a
# warning. The function is run alone, with rm a stub that fails its first call, or all of them.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

sed -n '/^remove_ours() {$/,/^}$/p' "$TOOLING/readme/common.sh" > "$WORK/remove_ours.sh"
[ -s "$WORK/remove_ours.sh" ] || { fail "no remove_ours in common.sh"; finish; }
real_rm="$(command -v rm)"
stub sleep <<'EOF2'
exit 0
EOF2
run() {  # <how many rm calls fail>; the profile, then the verdict, on stdout
  mkdir -p "$WORK/out/profile"
  : > "$WORK/rm-calls"
  stub rm <<EOF2
echo x >> "$WORK/rm-calls"
if [ "\$(wc -l < "$WORK/rm-calls")" -le $1 ]; then exit 1; fi
exec "$real_rm" "\$@"
EOF2
  # shellcheck disable=SC2016  # expanded by the inner bash
  capture "$WORK/run.out" "$TEST_BASH" -c '
set -euo pipefail
die() { echo "die: $*"; exit 1; }; warn() { echo "warn: $*"; }
OUT="$1/out"
. "$1/remove_ours.sh"
remove_ours "$1/out/profile"
echo finished' _ "$WORK"
}

run 1
has "$WORK/run.out" '^finished$' || fail "one failed rm ended the run: $(tail -2 "$WORK/run.out")"
[ ! -e "$WORK/out/profile" ] || fail "the profile stayed although the second try could delete it"
run 99
has "$WORK/run.out" '^finished$' || fail "a folder that will not go ended the run: $(tail -2 "$WORK/run.out")"
has "$WORK/run.out" '^warn: could not delete' || fail "no warning for the folder that stayed"
# The stub must not stand in for the rm that removes the scratch folder.
"$real_rm" -f "$STUBS/rm"
finish
