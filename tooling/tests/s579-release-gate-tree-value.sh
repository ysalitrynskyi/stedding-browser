#!/usr/bin/env bash
# tooling/win/release-gate.sh --tree stops the gate unless the checkout is on that tree. An
# empty or missing hash skipped the check without a word and the gate ran; it is a usage
# error now, before anything starts.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_gate_repo "$repo"
echo ok > "$WORK/build-win-release"

for args in "--tree|" "--no-arm|--tree"; do
  IFS='|' read -r -a extra <<<"$args"
  [ "${args: -1}" = '|' ] && extra+=("")
  rm -f "$GATE_LOG"
  capture "$WORK/out" "$repo/tooling/win/release-gate.sh" 0.2.1 0.2.0 --no-sanitizers --no-drive "${extra[@]}"
  [ "$RC" -eq 2 ] || fail "'${args//|/ }' (an empty or missing hash): exit $RC, not 2"
  [ ! -s "$GATE_LOG" ] || fail "'${args//|/ }': the gate ran: $(head -1 "$GATE_LOG")"
done

finish
