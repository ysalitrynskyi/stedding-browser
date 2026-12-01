#!/usr/bin/env bash
# Makes the disk and the first-boot seed of the Linux test VM (docs/HANDOFF.md, "The Linux
# build"), in WSL on the PC: Ubuntu 24.04's cloud image, checked against Ubuntu's SHA256SUMS,
# converted to a Hyper-V disk, and a NoCloud seed ISO from tooling/linux/vm-user-data.yaml.
# tooling/win/linux-vm.ps1 then makes the VM from them.
#
#   tooling/linux/vm-image.sh <out dir> <public key file>... [--size 64G] [--user NAME]
#
# The out dir is where Hyper-V reads the files (a /mnt/c path). Each key file is an SSH
# public key the VM accepts. The image is kept in ~/.cache/stedding-vm for the next run.

set -euo pipefail

main() {
  local out="" size=64G user="${USER:-stedding}" keys=() arg
  while [ $# -gt 0 ]; do
    arg="$1"
    case "$arg" in
      --size) size="$2"; shift 2 ;;
      --user) user="$2"; shift 2 ;;
      -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
      *) if [ -z "$out" ]; then out="$arg"; else keys+=("$arg"); fi; shift ;;
    esac
  done
  [ -n "$out" ] && [ "${#keys[@]}" -gt 0 ] || { sed -n '7,8p' "$0" >&2; exit 2; }
  for k in qemu-img cloud-localds sha256sum curl; do
    command -v "$k" >/dev/null || { echo "missing $k: sudo apt-get install -y qemu-utils cloud-image-utils curl" >&2; exit 1; }
  done

  local here base cache img sums
  here="$(cd "$(dirname "$0")" && pwd)"
  base="https://cloud-images.ubuntu.com/noble/current"
  img="noble-server-cloudimg-amd64.img"
  cache="$HOME/.cache/stedding-vm"
  mkdir -p "$cache" "$out"
  sums="$cache/SHA256SUMS"
  curl -fsSL "$base/SHA256SUMS" -o "$sums"
  if ! (cd "$cache" && grep " \*\?$img\$" SHA256SUMS | sed 's/ \*/  /' | sha256sum -c --status 2>/dev/null); then
    echo "downloading $img" >&2
    curl -fsSL --retry 3 "$base/$img" -o "$cache/$img"
    (cd "$cache" && grep " \*\?$img\$" SHA256SUMS | sed 's/ \*/  /' | sha256sum -c -) ||
      { echo "the image does not match Ubuntu's SHA256SUMS" >&2; exit 1; }
  fi

  # qemu-img resizes a qcow2 and not a VHDX, so a copy grows first.
  echo "converting to $out/disk.vhdx ($size)" >&2
  rm -f "$out/disk.vhdx" "$cache/sized.qcow2"
  cp "$cache/$img" "$cache/sized.qcow2"
  qemu-img resize -f qcow2 "$cache/sized.qcow2" "$size" >/dev/null
  qemu-img convert -f qcow2 -O vhdx -o subformat=dynamic "$cache/sized.qcow2" "$out/disk.vhdx"
  rm -f "$cache/sized.qcow2"

  local seed key_lines="" k line
  seed="$(mktemp -d)"
  for k in "${keys[@]}"; do
    while IFS= read -r line; do
      line="${line%$'\r'}"
      [ -n "$line" ] && key_lines+="      - $line"$'\n'
    done < "$k"
  done
  awk -v keys="${key_lines%$'\n'}" -v user="$user" \
    '{ gsub(/@USER@/, user) } /^@SSH_KEYS@$/ { print keys; next } { print }' \
    "$here/vm-user-data.yaml" > "$seed/user-data"
  printf 'instance-id: stedding-linux-%s\nlocal-hostname: stedding-linux\n' "$(date +%s)" > "$seed/meta-data"
  cloud-localds "$out/seed.iso" "$seed/user-data" "$seed/meta-data"
  rm -rf "$seed"
  echo "ready: $out/disk.vhdx and $out/seed.iso" >&2
}

main "$@"
