#!/usr/bin/env bash
# `cmd | grep -q` under pipefail says no now and then although the text is there: grep stops
# at the match and cmd dies of its next write. CI's tr writes what follows the last newline
# on its own, and a4-flatpak-publish-version.sh failed there once (2026-12-22). The scripts
# use lib.sh's matches, and tooling/check-repo shell refuses the other.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh check-repo || finish
write_pin "$repo" 150.0.1.1
q=q  # so that this file does not trip the check it tests

cat > "$repo/tooling/late" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"
says() { printf 'one\nStedding 0.9.1\n'; sleep 0.1; printf 'three\n'; }
says | matches -E 'Stedding 0\.9\.1$' || { echo "missed what is there"; exit 1; }
if says | matches 'Stedding 0.9.2'; then echo "found what is not there"; exit 1; fi
if : | matches .; then echo "found something in nothing"; exit 1; fi
says | LC_ALL=C matches -v -x one || { echo "grep's options are lost"; exit 1; }
SH
chmod +x "$repo/tooling/late"
capture "$WORK/late" "$repo/tooling/late"
[ "$RC" -eq 0 ] || fail "matches: $(tail -1 "$WORK/late")"
rm "$repo/tooling/late"

# refused LINE...: whether check-repo names the script made of them.
refused() {
  printf '%s\n' '#!/usr/bin/env bash' 'set -o pipefail' "$@" > "$repo/tooling/probe"
  git -C "$repo" add -A
  capture "$WORK/out" python3 "$repo/tooling/check-repo" shell
  has "$WORK/out" 'tooling/probe:3: pipes into grep -q'
}
# shellcheck disable=SC2016  # the probe's own text
{
  refused "git log | grep -$q fix" || fail "git log into grep -q passed"
  refused 'gpg --verify x |' "  grep -a${q}E '^VALIDSIG'" || fail "a pipe over two lines passed"
  refused "tr a b < f | LC_ALL=C grep -a -$q -E x" || fail "options before -q passed"
  refused "printf '%s' '\$tag' | grep -$q '^v'" && fail "a printf of one value refused"
  refused "tail -1 '\$log' | grep -$q done" && fail "one line of a log refused"
  refused 'grep -q fix notes.txt' && fail "grep -q on a file refused"
}
finish
