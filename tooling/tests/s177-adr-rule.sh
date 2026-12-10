#!/usr/bin/env bash
# tooling/check-repo adrs enforces docs/decisions/README.md's rule for changing a
# decision: an ADR that amends or supersedes another is named in that other's Status,
# and every amendment is dated. Before, only the file's shape was checked, and seven
# amended ADRs did not name the ADR that amended them.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" check-repo || finish
mkdir -p "$repo/docs/decisions"
# adr NUMBER STATUS [BODY]: an ADR of the right shape.
adr() {
  printf '# %s — Test %s\n\nStatus: %s\nDate: 2026-12-10\n\n## Context\n\nx\n\n## Decision\n\nx\n\n## Consequences\n\nx\n%s' \
    "$1" "$1" "$2" "${3:-}" > "$repo/docs/decisions/$1-test-$1.md"
}
run() {
  git -C "$repo" add -A
  capture "$WORK/$1.out" python3 "$repo/tooling/check-repo" adrs
}

adr 0001 "Accepted."
adr 0002 "Accepted (2026-12-10). Amends ADR 0001 on its second point."
adr 0003 "Accepted; amended by a later thought."
adr 0004 "Accepted." $'\n## Amendment: the third point\n\nx\n'
run broken
[ "$RC" -ne 0 ] || fail "check-repo adrs passed ADRs that break the change rule"
has "$WORK/broken.out" '0001-test-0001.md: ADR 0002 amends it, and its Status does not name ADR 0002' ||
  fail "an amended ADR that does not name its amender is not reported"
has "$WORK/broken.out" '0003-test-0003.md: an amendment in its Status has no date and names no ADR' ||
  fail "an undated amendment in a Status is not reported"
has "$WORK/broken.out" '0004-test-0004.md: amendment heading without a date' ||
  fail "an undated amendment heading is not reported"

adr 0001 "Accepted. Amended by [ADR 0002](0002-test-0002.md) (2026-12-10): its second point."
adr 0003 "Accepted; amended 2026-12-10: a later thought."
adr 0004 "Accepted." $'\n## Amendment, 2026-12-10: the third point\n\nx\n'
run fixed
[ "$RC" -eq 0 ] || fail "check-repo adrs fails ADRs that keep the rule: $(grep -v '^ *ok' "$WORK/fixed.out" | grep . | head -2)"
finish
