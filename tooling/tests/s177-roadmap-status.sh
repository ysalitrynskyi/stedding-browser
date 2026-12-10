#!/usr/bin/env bash
# ROADMAP and PRODUCT carry a status against the series: tooling/check-repo status fails
# a ROADMAP acceptance criterion with no status (**Met**, **Partial**, **Not met**,
# **No tooling**, **TBD**), and a spec row cited in ROADMAP or PRODUCT that its spec does
# not have. Before, a criterion read as met by saying nothing, and a citation was not
# checked.
# The backquotes in single quotes are Markdown, not commands.
# shellcheck disable=SC2016
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" check-repo || finish
mkdir -p "$repo/docs/features"
printf '# Feature: Things\n\n| Id | Behaviour | Test | State |\n|---|---|---|---|\n| Q1 | One. | `T.One` | built |\n| Q2 | Two. | none | gap |\n' \
  > "$repo/docs/features/things.md"
cat > "$repo/docs/ROADMAP.md" <<'MD'
# Roadmap

## M1 — One

Acceptance criteria:

- The first thing works. **Met:** it does.
- The second thing works on every platform, which takes a
  long sentence to say.
- The third thing (`features/things.md` Q1, Q3).

## M2 — Two

Acceptance criteria:

- Measured. **TBD:** not yet.
MD
cat > "$repo/docs/PRODUCT.md" <<'MD'
# Product

- **Thing** **[1.0]** — it does (`features/things.md` Q1, Q2; `features/gone.md` Z1).
MD
run() {
  git -C "$repo" add -A
  capture "$WORK/$1.out" python3 "$repo/tooling/check-repo" status
}

run broken
[ "$RC" -ne 0 ] || fail "check-repo status passed criteria without a status"
has "$WORK/broken.out" 'docs/ROADMAP.md:8: acceptance criterion without a status' ||
  fail "a criterion of two lines without a status is not reported"
has "$WORK/broken.out" 'docs/ROADMAP.md:10: acceptance criterion without a status' ||
  fail "the last criterion of a list without a status is not reported"
has "$WORK/broken.out" 'docs/ROADMAP.md:6: acceptance criterion' &&
  fail "a criterion with a status is reported"
has "$WORK/broken.out" 'docs/ROADMAP.md:10: cites Q3 of features/things.md, which has no such row' ||
  fail "a citation of a missing row in ROADMAP is not reported"
has "$WORK/broken.out" 'docs/PRODUCT.md:3: cites features/gone.md, which does not exist' ||
  fail "a citation of a missing spec in PRODUCT is not reported"

sed -i.bak -e 's/which takes a$/which takes a **Partial:**/' -e 's/Q1, Q3)\./Q1). **Not met:** Q2 is a gap./' \
  "$repo/docs/ROADMAP.md"
sed -i.bak -e 's/; `features\/gone.md` Z1//' "$repo/docs/PRODUCT.md"
rm -f "$repo"/docs/*.bak
run fixed
[ "$RC" -eq 0 ] || fail "check-repo status fails docs that keep the rule: $(grep -v '^ *ok' "$WORK/fixed.out" | grep . | head -2)"
finish
