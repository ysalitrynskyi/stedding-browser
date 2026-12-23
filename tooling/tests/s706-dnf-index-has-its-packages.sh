#!/usr/bin/env bash
# updates/rpm is read from main by every installed copy, so an index pushed before its
# packages are in the release fails their updates (S-706). tooling/check-repo asks GitHub for
# an index main does not have: each package there, and the build the index names. An index
# main has already is not asked about, so a check needs no network.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

python="$(command -v python3 || command -v python)"
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" check-repo
digest="$(printf 'c3%.0s' $(seq 32))"
index() {  # <version> [address]
  local at="$repo/updates/rpm/x86_64/repodata"
  rm -rf "$at"; mkdir -p "$at"
  printf '<metadata xmlns="http://linux.duke.edu/metadata/common"><package type="rpm"><name>stedding</name><checksum type="sha256" pkgid="YES">%s</checksum><location xml:base="%s" href="stedding-%s.rpm"/></package></metadata>' \
    "$digest" "${2:-https://github.com/test/stedding/releases/download/v$1/}" "$1" | gzip -n > "$at/0-primary.xml.gz"
}
stub gh <<GH
printf '%s\n' "\$*" >> "$WORK/calls"
[ -s "$WORK/assets" ] || exit 1
cat "$WORK/assets"
GH
for_python gh
check() {  # <name>
  : > "$WORK/calls"
  capture "$WORK/$1.out" "$python" "$repo/tooling/check-repo" dnf
}
holds() { printf '{"assets":[{"name":"%s","digest":"sha256:%s"}]}' "$1" "$2" > "$WORK/assets"; }

index 0.9.0
git -C "$repo" add -A
git -C "$repo" commit -q -m "0.9.0"
git -C "$repo" update-ref refs/remotes/origin/main HEAD
: > "$WORK/assets"
check same
[ "$RC" -eq 0 ] && [ ! -s "$WORK/calls" ] || fail "an index main already has was asked about: $(tail -1 "$WORK/same.out")"

index 0.9.1
check offline
[ "$RC" -ne 0 ] || fail "GitHub did not answer and the index passed"
holds stedding-0.9.0.rpm "$digest"
check early
has "$WORK/early.out" 'v0.9.1 has no stedding-0.9.1.rpm yet' || fail "the package is not up and the index passed: $(tail -1 "$WORK/early.out")"
holds stedding-0.9.1.rpm "$(printf 'd4%.0s' $(seq 32))"
check another
has "$WORK/another.out" 'another build' || fail "another build is up and the index passed: $(tail -1 "$WORK/another.out")"
holds stedding-0.9.1.rpm "$digest"
check up
[ "$RC" -eq 0 ] || fail "the packages are up and the index is refused: $(tail -1 "$WORK/up.out")"
has "$WORK/calls" 'repos/test/stedding/releases/tags/v0.9.1' || fail "GitHub was not asked for v0.9.1"
index 0.9.1 https://example.invalid/
check elsewhere
[ "$RC" -ne 0 ] || fail "an index of another site's packages passed"
finish
