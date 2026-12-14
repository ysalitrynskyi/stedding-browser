#!/usr/bin/env bash
# The About page's license line links the Chromium project by name, and branding keeps that
# name as it is. It recognised the link only when the name was followed at once by the
# placeholder that closes it; six translations put a closing quote, a case ending or a
# right-to-left mark between (BACKLOG S-579, the 2026-11-22 review's T02-01), and their
# link to chromium.org read Stedding. The name elsewhere still becomes Stedding.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
# The locales' own quotation marks are the text under test, not shell quotes.
# shellcheck disable=SC1111
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

mkdir -p "$WORK/brand"
cp "$TOOLING/brand/product_name.py" "$WORK/brand/"
rewrite() {
  python3 -I -c 'import sys; sys.path.insert(0, sys.argv[1]); import product_name; print(product_name.rewrite_text(sys.argv[2], "Stedding"), end="")' \
    "$WORK/brand" "$1"
}
expect() {  # <what> <text> <expected>
  local got
  got="$(rewrite "$2")"
  [ "$got" = "$3" ] || fail "$1: got '$got', wanted '$3'"
}
link='<ph name="BEGIN_LINK_CHROMIUM" />'
end='<ph name="END_LINK_CHROMIUM" />'
expect "English" "Chromium is made possible by the ${link}Chromium${end} open source project" \
  "Stedding is made possible by the ${link}Chromium${end} open source project"
expect "closing quotes (Lithuanian)" "„Chromium“ is ${link}„Chromium“${end} project" \
  "„Stedding“ is ${link}„Chromium“${end} project"
expect "a case ending (Estonian)" "Chromium is ${link}Chromiumi${end} project" \
  "Stedding is ${link}Chromiumi${end} project"
expect "a right-to-left mark (Hebrew)" "Chromium is ${link}Chromium"$'\xe2\x80\x8f'"${end} project" \
  "Stedding is ${link}Chromium"$'\xe2\x80\x8f'"${end} project"
expect "a space (Nepali)" "Chromium is ${link}Chromium ${end} project" \
  "Stedding is ${link}Chromium ${end} project"
expect "a name outside any link" "Open Chromium now" "Open Stedding now"
expect "a name between two links" "${link}Chromium${end} and Chromium and ${link}Chromium${end}" \
  "${link}Chromium${end} and Stedding and ${link}Chromium${end}"
finish
