#!/usr/bin/env bash
# tooling/check-repo paths refuses a secret key in a tracked file, in the formats keys have
# today: sk- keys with hyphenated parts (sk-proj-, sk-ant-api03-, sk-or-v1-) and GitHub's
# fine-grained github_pat_ tokens. It knew only the old sk- form and the gh?_ tokens. The
# keys are made up here at run time, so this file holds none; a test's own made-up token
# says TESTONLY in it and passes.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" check-repo || finish
run() {
  git -C "$repo" add -A
  capture "$WORK/out" python3 "$repo/tooling/check-repo" paths
}

tail40="$(printf 'a1B2c3D4e5%.0s' 1 2 3 4)"
for key in "sk-proj-$tail40" "sk-ant-api03-$tail40" "sk-or-v1-$tail40" "github_pat_11ABCDEFG_$tail40"; do
  printf 'key = %s\n' "$key" > "$repo/notes.txt"
  run
  [ "$RC" -ne 0 ] || fail "${key%%"$tail40"}...: passed"
  has "$WORK/out" 'notes.txt:1: (API secret key|GitHub token) in a public repository' ||
    fail "${key%%"$tail40"}...: not named: $(tail -1 "$WORK/out")"
done

# Plain words, and a test's made-up token that says so.
printf 'a task-based list of the risk-assessment steps\n"github_pat_11TESTONLY0000000000_%s"\n' \
  "$tail40" > "$repo/notes.txt"
run
[ "$RC" -eq 0 ] || fail "plain words or a TESTONLY token refused: $(grep notes.txt "$WORK/out" | head -1)"

finish
