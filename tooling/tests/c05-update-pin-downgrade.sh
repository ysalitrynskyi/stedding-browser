#!/usr/bin/env bash
# tooling/update-pin orders versions by number: a stable release older than the pin (the
# pin ahead of stable, ADR 0007, or a rollback of stable) is reported and never proposed
# or taken, unless --to names it. A newer one is taken as before.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

pin=150.0.7000.50
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh update-pin
write_pin "$repo" "$pin" 1111111111111111111111111111111111111111
for script in sync-chromium apply-patches; do
  cat > "$repo/tooling/$script" <<EOF
#!/usr/bin/env bash
echo "$script \$*" >> "$WORK/calls.log"
EOF
  chmod +x "$repo/tooling/$script"
done
git -C "$repo" add -A
git -C "$repo" commit -q -m "tooling"
export DEPOT_TOOLS_DIR="$WORK/depot_tools"
mkdir -p "$DEPOT_TOOLS_DIR"
# chromiumdash's newest Mac stable, and upstream's tags, are whatever the test says.
stub curl <<EOF
printf '[{"version": "%s"}]\n' "\$(cat "$WORK/stable")"
EOF
cat > "$DEPOT_TOOLS_DIR/git" <<'EOF'
#!/usr/bin/env bash
if [ "${1:-}" = ls-remote ]; then
  for a in "$@"; do case "$a" in refs/tags/*) printf '2222222222222222222222222222222222222222\t%s\n' "$a" ;; esac; done
  exit 0
fi
exec "$REAL_GIT" "$@"
EOF
chmod +x "$DEPOT_TOOLS_DIR/git"

pin_now() { sed -n 's/^CHROMIUM_TAG=//p' "$repo/tooling/chromium-version"; }
new_round() {
  git -C "$repo" checkout -q -- tooling/chromium-version
  rm -f "$WORK/calls.log"
  touch "$WORK/calls.log"
}

# Stable behind the pin, on an older milestone and on the pin's own: nothing proposed,
# nothing moved.
for stable in 149.0.7100.10 150.0.6999.99 150.0.700.400; do
  printf '%s\n' "$stable" > "$WORK/stable"
  new_round
  capture "$WORK/check-$stable.out" "$repo/tooling/update-pin"
  [ "$RC" -eq 0 ] || fail "stable $stable: the check exited $RC"
  has "$WORK/check-$stable.out" 'update-pin --apply' && fail "stable $stable: the check proposes --apply"
  has "$WORK/check-$stable.out" 'ahead' || fail "stable $stable: the check does not say the pin is ahead"
  capture "$WORK/apply-$stable.out" "$repo/tooling/update-pin" --apply
  [ "$(pin_now)" = "$pin" ] || fail "stable $stable: --apply moved the pin to $(pin_now)"
  [ -s "$WORK/calls.log" ] && fail "stable $stable: --apply ran $(head -1 "$WORK/calls.log")"
done

# Stable ahead of the pin by number (7000.100 after 7000.50): taken.
printf '150.0.7000.100\n' > "$WORK/stable"
new_round
capture "$WORK/newer.out" "$repo/tooling/update-pin" --apply
[ "$RC" -eq 0 ] || fail "a newer stable: --apply exited $RC: $(tail -1 "$WORK/newer.out")"
[ "$(pin_now)" = 150.0.7000.100 ] || fail "a newer stable: the pin is $(pin_now)"
has "$WORK/calls.log" '^sync-chromium --point-release$' || fail "a newer stable: no point-release sync"

# --to in check mode: the command it proposes keeps the --to (S-579 T07-04); plain --apply
# would take the newest stable instead.
new_round
capture "$WORK/to-check.out" "$repo/tooling/update-pin" --to 149.0.7100.10
[ "$RC" -eq 0 ] || fail "--to in check mode: exited $RC: $(tail -1 "$WORK/to-check.out")"
has "$WORK/to-check.out" 'update-pin --to 149\.0\.7100\.10 --apply' ||
  fail "--to in check mode proposes: $(grep -a 'update-pin' "$WORK/to-check.out" | tail -1)"
[ "$(pin_now)" = "$pin" ] || fail "--to in check mode moved the pin to $(pin_now)"

# --to names an older version: taken, said to be a downgrade.
new_round
capture "$WORK/to.out" "$repo/tooling/update-pin" --to 149.0.7100.10 --apply
[ "$RC" -eq 0 ] || fail "--to an older version: exited $RC: $(tail -1 "$WORK/to.out")"
[ "$(pin_now)" = 149.0.7100.10 ] || fail "--to an older version: the pin is $(pin_now)"
has "$WORK/to.out" 'older|downgrade' || fail "--to an older version: not said to be older"

# A checkout holding somebody's work, which the sync would refuse: the pin stays put.
export CHROMIUM_SRC="$WORK/chromium/src"
make_repo "$CHROMIUM_SRC"
echo "upstream" > "$CHROMIUM_SRC/work.cc"
git -C "$CHROMIUM_SRC" add work.cc
git -C "$CHROMIUM_SRC" commit -q -m "upstream"
echo "a fix in progress" >> "$CHROMIUM_SRC/work.cc"
printf '150.0.7000.100\n' > "$WORK/stable"
new_round
capture "$WORK/dirty.out" "$repo/tooling/update-pin" --apply
[ "$RC" -ne 0 ] || fail "a checkout with work in it: --apply exited 0"
[ "$(pin_now)" = "$pin" ] || fail "a checkout with work in it: the pin moved to $(pin_now)"
finish
