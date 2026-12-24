#!/usr/bin/env bash
# For two months the README showed a feature with a picture that had nothing of the browser
# in it and no words under it: a stand-in, behind a "CONFIRM once built" nobody came back to.
# tooling/check-repo pictures now wants a caption, and a row that says what of the browser is
# in sight, for each picture, and a backlog id beside a look that is put off.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
# shellcheck disable=SC2016  # the backquotes are Markdown's
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh check-repo || finish
write_pin "$repo" 150.0.1.1
mkdir -p "$repo/docs/images/readme" "$repo/tooling/readme"
touch "$repo/docs/images/readme/"{tour,app}.webp

app='<img src="docs/images/readme/app.webp" alt="A radio in its own window">'
readme() { printf '%s\n' '<picture><img src="docs/images/readme/tour.webp" alt="A tour"></picture>' "$@" > "$repo/README.md"; }
table() {
  printf '%s\n' '## The pictures the README shows' '' '| Picture | Shows | In sight | From |' '|---|---|---|---|' \
    '| `readme/tour.webp` | The tour | The window | The film |' "$@" '' '## Next' > "$repo/tooling/readme/README.md"
}
check() { git -C "$repo" add -A; capture "$WORK/out" python3 "$repo/tooling/check-repo" pictures; }

captioned="<table><tr><td>$app<br><b>Apps.</b> A radio site in its own window</td></tr></table>"
row='| `readme/app.webp` | An app | Its window over the browser | 0.7.11 |'

readme "$captioned"; table "$row"; check
[ "$RC" -eq 0 ] || fail "a captioned picture with its row failed: $(tail -1 "$WORK/out")"

readme "<p>$app</p>"; table "$row"; check
has "$WORK/out" 'app.webp has no words under it' || fail "a picture without a caption passed"

readme "<table><tr><td>$app</td></tr></table>"; check
has "$WORK/out" 'app.webp has no words under it' || fail "a table cell with the picture alone passed"

readme "$captioned"; table; check
has "$WORK/out" 'no row for docs/images/readme/app.webp' || fail "a picture without a row passed"

table '| `readme/app.webp` | An app |  | 0.7.11 |'; check
has "$WORK/out" 'leaves a column empty' || fail "a row that does not say what is in sight passed"

readme; table "$row"; check
has "$WORK/out" 'the README does not show it' || fail "a row for a picture that is gone passed"

readme "$captioned"; rm "$repo/docs/images/readme/app.webp"; check
has "$WORK/out" 'no such picture: docs/images/readme/app.webp' || fail "a missing picture passed"

touch "$repo/docs/images/readme/app.webp"
echo '# A stand-in. CONFIRM once built.' > "$repo/tooling/readme/late.sh"; check
has "$WORK/out" 'late.sh:1: a look put off' || fail "a look put off without a backlog id passed"
echo '# A stand-in. CONFIRM once built (S-1).' > "$repo/tooling/readme/late.sh"; check
[ "$RC" -eq 0 ] || fail "a look put off with its backlog id failed: $(tail -1 "$WORK/out")"

finish
