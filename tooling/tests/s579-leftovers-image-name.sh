#!/usr/bin/env bash
# tooling/leftovers lists a mounted Stedding disk image by its whole mount point. hdiutil
# info separates its fields with tabs, and a release image's volume name has a space in it
# ("Stedding 0.7.9"); split on any blank, the line's last field was "0.7.9", so no image
# was ever listed or detached. Only the list runs here, never --clean.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh leftovers
write_pin "$repo" 150.0.1.1
stub pgrep <<'EOF2'
exit 1
EOF2
stub lsof <<'EOF2'
exit 0
EOF2
stub ps <<EOF2
if [ "\$*" = "-axo pid=,command=" ]; then
  /bin/ps -axo pid=,command= | grep -F "$WORK/" || true
else
  /bin/ps "\$@"
fi
EOF2
stub hdiutil <<'EOF2'
printf 'image-path      : /tmp/Stedding-0.7.9-mac-arm64.dmg\n'
printf '/dev/disk9\tGUID_partition_scheme\t\n'
printf '/dev/disk9s1\t41504653-0000-11AA-AA11-00306543ECAC\t/Volumes/Stedding 0.7.9\n'
printf '/dev/disk10s1\t41504653-0000-11AA-AA11-00306543ECAC\t/Volumes/Backups\n'
EOF2

capture "$WORK/out" "$repo/tooling/leftovers"
has "$WORK/out" 'mounted Stedding disk images' || fail "the mounted image was not listed: $(cat "$WORK/out")"
has "$WORK/out" '^ +/Volumes/Stedding 0\.7\.9$' || fail "the image is not named by its whole mount point"
has "$WORK/out" 'Backups' && fail "another volume was listed as Stedding's"
finish
