#!/usr/bin/env bash
# tooling/check-pin: an early-stable pin with a later-dated respin of the milestone before
# it. chromiumdash lists the respin first by date, and check-pin took that as what Mac
# stable serves, so the daily workflow filed a false "rolled back" issue while most users
# were on the pin. What is served comes from versionhistory's releases with no end time.
# Run through check-pin's own main, with the network replaced by fixtures.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

cat > "$WORK/run.py" <<'PYX'
import importlib.machinery, os, sys, types
path, pin, dated, served = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
loader = importlib.machinery.SourceFileLoader("check_pin", path)
module = types.ModuleType(loader.name)
module.__file__ = path
loader.exec_module(module)
dated = dated.split(",")
served = {v: float(s) for v, s in (item.split("=") for item in served.split(","))}
module.read_pin = lambda: pin
module.fetch = lambda platform: dated if platform == "Mac" else []
module.fetch_slices = lambda platform: served if platform == "Mac" else {}
sys.exit(module.main(["check-pin"]))
PYX

# run NAME PIN DATED SERVED: check-pin's state for Mac stable listing DATED (newest by
# date first) and serving SERVED (version=share).
run() {
  : > "$WORK/github-output"
  GITHUB_OUTPUT="$WORK/github-output" capture "$WORK/$1.out" \
    python3 "$WORK/run.py" "$TOOLING/check-pin" "$2" "$3" "$4"
  [ "$RC" -eq 0 ] || fail "$1: check-pin exited $RC: $(tail -1 "$WORK/$1.out")"
  sed -n 's/^state=//p' "$WORK/github-output"
}

state="$(run respin 900.0.1000.12 899.0.900.40,900.0.1000.12,899.0.900.30 \
  899.0.900.40=0.6,900.0.1000.12=0.4)"
[ "$state" = current ] || fail "pin served to 40% beside a later-dated respin: state $state, not current"
has "$WORK/respin.out" 'rolled back|older milestone' && fail "a respin beside the served pin is reported as a rollback"

state="$(run early 900.0.1000.12 899.0.900.40,900.0.1000.12 899.0.900.40=0.995,900.0.1000.12=0.005)"
[ "$state" = current ] || fail "early-stable pin at 0.5% beside a later-dated respin: state $state, not current"

# A pin its platform no longer serves at all is still a rollback.
state="$(run pulled 900.0.1000.12 899.0.900.40,900.0.1000.12 899.0.900.40=1.0)"
[ "$state" = ahead ] || fail "a pin no longer served: state $state, not ahead"

# A build of the next milestone that chromiumdash lists but Mac serves to nobody now (its
# rollout pulled) is not one the pin must follow (S-579 T03-01).
state="$(run gone 900.0.1000.20 901.0.1100.4,900.0.1000.20 900.0.1000.20=1.0)"
[ "$state" = current ] || fail "a pulled rollout of the next milestone: state $state, not current"
finish
