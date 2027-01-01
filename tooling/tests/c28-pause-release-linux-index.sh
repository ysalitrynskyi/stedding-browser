#!/usr/bin/env bash
# tooling/pause-release named the wrong release for Linux's indexes (BACKLOG S-836). Pausing or
# resuming a release that is not the newest told WSL to make the indexes from an older version,
# over ones that offer the newest; and pausing the newest fell back to the release before it even
# when that one is paused too. Linux is to offer the newest release that is not paused once the
# command is done, and nothing is asked for when it does already. gh is a stub: v0.8.1, v0.8.0
# and v0.7.12, each with Linux packages, 0.8.0 paused, the dnf index at 0.8.1.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" pause-release lib.sh
write_pin "$repo" 1.0.0.1
git -C "$repo" remote add origin https://github.com/test/stedding
printf '#!/usr/bin/env bash\nexit 0\n' >"$repo/tooling/publish-appcast"
chmod +x "$repo/tooling/publish-appcast"

stub gh <<'SH'
case "$1 $2" in
  "release list") printf 'v0.8.1\nlinux-apt\nv0.8.0\nv0.7.12\n' ;;
  "release view")
    case "$*" in *--json*) printf 'Stedding.dmg\nstedding-stable_%s-1_amd64.deb\n' "${3#v}" ;; esac ;;
esac
SH

# index_at VERSION: the dnf index offers it.
index_at() {
  mkdir -p "$repo/updates/rpm/x86_64/repodata"
  printf '<location xml:base="https://github.com/test/stedding/releases/download/v%s/" href="a.rpm"/>\n' "$1" |
    gzip -c >"$repo/updates/rpm/x86_64/repodata/0-primary.xml.gz"
}
item() { printf '<item>\n<sparkle:shortVersionString>%s</sparkle:shortVersionString>\n%s\n</item>\n' "$1" "${2:-}"; }
mkdir -p "$repo/updates/paused"
item 0.8.1 >"$repo/updates/appcast.xml"

# expect VERSION|"" ARGS...: the --index-from the command prints, or none.
expect() {
  local want="$1" got
  shift
  capture "$WORK/out" "$repo/tooling/pause-release" "$@" --check
  [ "$RC" -eq 0 ] || fail "$how, $*: exited $RC: $(tail -1 "$WORK/out")"
  got="$(sed -n 's/.*--index-from \([0-9.]*\).*/\1/p' "$WORK/out")"
  [ "$got" = "$want" ] || fail "$how, $*: Linux's indexes from '$got', not '$want'"
}

# 0.8.0's pause is in updates/paused/ (the Mac's), or a mark in the Windows feed alone.
for how in mac windows; do
  rm -f "$repo/updates/paused/"*
  if [ "$how" = mac ]; then
    echo '{}' >"$repo/updates/paused/appcast-0.8.0.json"
    { item 0.8.1; item 0.8.0; item 0.7.12; } >"$repo/updates/appcast-windows.xml"
  else
    { item 0.8.1; item 0.8.0 '<stedding:paused></stedding:paused>'; item 0.7.12; } \
      >"$repo/updates/appcast-windows.xml"
  fi
  index_at 0.8.1
  expect "" 0.8.0
  expect "" 0.8.0 --resume
  expect "" 0.7.12
  expect 0.7.12 0.8.1
  # 0.8.1 paused on Linux: its resume brings it back.
  index_at 0.7.12
  expect 0.8.1 0.8.1 --resume
done
finish
