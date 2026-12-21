#!/usr/bin/env bash
# tooling/seen-red --pc copies each diff into one folder on the PC. It named each copy by
# the diff's own file name, so two diffs both called break.diff (one per fix, from two
# folders) went to the same place: the second copy replaced the first, every check passed
# on the one left, and the second `git apply` of that same diff failed with the first
# already in (2026-12-21, eight fixers' break.diff files). Each copy now has a name of its
# own, and the diffs go in and come out under those names.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh seen-red || finish
write_pin "$repo" 150.0.1.1
export CHROMIUM_ROOT="$WORK/chromium"
make_repo "$CHROMIUM_ROOT/src"

mkdir -p "$WORK/one" "$WORK/two"
printf -- '--- a/a.cc\n+++ b/a.cc\n@@ -1 +1 @@\n-1\n+2\n' > "$WORK/one/break.diff"
printf -- '--- a/b.cc\n+++ b/b.cc\n@@ -1 +1 @@\n-1\n+2\n' > "$WORK/two/break.diff"

# The PC: every copy lands in $WORK/pc under the name it was given; every command the
# PC's git runs is kept, in order, in $WORK/pc-commands.
mkdir -p "$WORK/pc"
cat > "$repo/tooling/pc-round" <<'EOF'
#!/usr/bin/env bash
for a in "$@"; do [ "$a" = --dry-run ] && { echo "both checkouts at aaaaaaaaaaaa"; exit 0; }; done
exit 1
EOF
chmod +x "$repo/tooling/pc-round"
stub scp <<'EOF'
for a in "$@"; do from="$to"; to="$a"; done
name="${to##*/}"
cp "$from" "$WORK/pc/$name"
[ "$name" = cmd.sh ] && cat "$from" >> "$WORK/pc-commands"
exit 0
EOF
stub ssh <<'EOF'
case "$*" in
  *Get-Process*|*New-Item*) exit 0 ;;
  *bash.exe*) echo SEEN_RED_RC=0 ;;
esac
EOF
export WORK

capture "$WORK/run.out" env STEDDING_PC_HOST=pc 'STEDDING_PC_SRC=C:\src' \
  "$repo/tooling/seen-red" --pc --unit 'FooTest.Bar' "$WORK/one/break.diff" "$WORK/two/break.diff"

copies=$(find "$WORK/pc" -name '*.diff' | wc -l | tr -d ' ')
[ "$copies" = 2 ] || fail "two diffs of the same name made $copies copies on the PC, not 2"
for d in one two; do
  match=""
  for c in "$WORK"/pc/*.diff; do cmp -s "$c" "$WORK/$d/break.diff" && match="$c"; done
  [ -n "$match" ] || fail "the PC has no copy of $d/break.diff"
done
for c in "$WORK"/pc/*.diff; do
  name="${c##*/}"
  has "$WORK/pc-commands" "git apply \"\\\$J/$name\";" ||
    fail "$name is not put in on the PC: $(head -3 "$WORK/pc-commands")"
  has "$WORK/pc-commands" "git apply -R \"\\\$J/$name\"" ||
    fail "$name is not taken out on the PC"
done
finish
