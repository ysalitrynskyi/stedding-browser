#!/usr/bin/env bash
# tooling/linux/flatpak.sh publish uploaded the aarch64 build of a version that no ARM machine
# had run (ADR 0041, point 4; S-736). It asks tooling/arm-check first, and uploads nothing
# unless the version's ARM check has passed.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh arm-check linux/flatpak.sh || finish
printf '0.9.1\n' > "$repo/VERSION"
write_pin "$repo" 150.0.1.1
git -C "$repo" remote add origin https://github.com/test/stedding
stub rclone <<STUB
echo "rclone \$*" >> "$WORK/calls"
STUB
stub curl <<'STUB'
printf 200
STUB
stub gh <<STUB
if [ "\$1 \$2" = "run list" ]; then cat "$WORK/runs"; exit "\$(cat "$WORK/status")"; fi
echo "gh \$*" >> "$WORK/calls"
STUB
for_python gh

pub="$WORK/pub"
mkdir -p "$pub/repo"
echo ref > "$pub/stedding.flatpakref"
n=0
for arch in x86_64 aarch64; do
  n=$((n + 1))
  id="aa$n"
  mkdir -p "$pub/repo/refs/heads/app/dev.stedding.Stedding/$arch" "$pub/repo/objects/aa"
  echo "$id" > "$pub/repo/refs/heads/app/dev.stedding.Stedding/$arch/stable"
  printf 'x\0Stedding 0.9.1\0y' > "$pub/repo/objects/aa/$n.commit"
done
# publish NAME STATUS RUNS: with these runs on GitHub, gh ending STATUS.
publish() {
  : > "$WORK/calls"
  printf '[%s]\n' "$3" > "$WORK/runs"
  echo "$2" > "$WORK/status"
  STEDDING_FLATPAK_REMOTE=r:bucket capture "$WORK/$1.out" "$repo/tooling/linux/flatpak.sh" publish "$pub"
}

publish unchecked 0 ""
[ "$RC" -ne 0 ] || fail "0.9.1 was published with no ARM check"
[ ! -s "$WORK/calls" ] || fail "with no ARM check, it uploaded: $(head -1 "$WORK/calls")"
has "$WORK/unchecked.out" 'tooling/arm-check files' || fail "it does not say what to run: $(tail -1 "$WORK/unchecked.out")"
publish offline 1 "$(arm_run "arm check 0.9.1" completed success)"
[ "$RC" -ne 0 ] || fail "0.9.1 was published with GitHub out of reach"
[ ! -s "$WORK/calls" ] || fail "with GitHub out of reach, it uploaded: $(head -1 "$WORK/calls")"
publish checked 0 "$(arm_run "arm check 0.9.1" completed success)"
[ "$RC" -eq 0 ] || fail "a checked version was refused: $(tail -1 "$WORK/checked.out")"
has "$WORK/calls" 'gh release upload v0\.9\.1 --repo test/stedding' || fail "a checked version was not published"
finish
