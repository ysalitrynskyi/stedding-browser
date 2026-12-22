#!/usr/bin/env bash
# tooling/linux/flatpak.sh publish uploaded whatever its repository held and then put
# stedding.flatpakref on the release: with a build step skipped, the new release offered
# the version before (audit 4). It reads each architecture's commit first.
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
# The ARM check of this version has passed (s736-flatpak-publish-arm-check.sh is about it).
stub gh <<STUB
echo "gh \$*" >> "$WORK/calls"
if [ "\$1 \$2" = "run list" ]; then echo '[$(arm_run "arm check 0.9.1" completed success)]'; fi
STUB
for_python gh

pub="$WORK/pub"
mkdir -p "$pub/repo"
echo ref > "$pub/stedding.flatpakref"
# holds ARCH SUBJECT: the repository's commit of ARCH, as ostree files it.
holds() {
  local id
  id="$(printf '%s' "$1$2" | shasum | cut -d' ' -f1)"
  mkdir -p "$pub/repo/refs/heads/app/dev.stedding.Stedding/$1" "$pub/repo/objects/${id:0:2}"
  echo "$id" > "$pub/repo/refs/heads/app/dev.stedding.Stedding/$1/stable"
  printf 'x\0%s\0y' "$2" > "$pub/repo/objects/${id:0:2}/${id:2}.commit"
}
publish() {
  : > "$WORK/calls"
  STEDDING_FLATPAK_REMOTE=r:bucket capture "$WORK/$1.out" "$repo/tooling/linux/flatpak.sh" publish "$pub"
}

holds x86_64 "Stedding 0.9.1"
publish one
[ "$RC" -ne 0 ] || fail "a repository without aarch64 was published"
holds aarch64 "Stedding 0.9.0 (aarch64)"
publish old
[ "$RC" -ne 0 ] || fail "a repository with 0.9.0 for aarch64 was published as 0.9.1"
has "$WORK/old.out" 'does not hold Stedding 0.9.1 for aarch64' || fail "it does not say what is missing: $(tail -1 "$WORK/old.out")"
holds aarch64 "Stedding 0.9.10 (aarch64)"
publish longer
[ "$RC" -ne 0 ] || fail "0.9.10 was taken for 0.9.1"
[ ! -s "$WORK/calls" ] || fail "something was uploaded before the check: $(head -1 "$WORK/calls")"
holds aarch64 "Stedding 0.9.1 (aarch64)"
publish good
has "$WORK/calls" 'gh release upload v0.9.1' || fail "a repository of this version was not published: $(tail -1 "$WORK/good.out")"
finish
