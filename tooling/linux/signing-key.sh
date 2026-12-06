#!/usr/bin/env bash
# Stedding's OpenPGP key for its Linux packages and their apt and dnf repositories (ADR 0039).
# It lives on the release PC, in WSL, as the Windows update key does (ADR 0026): a GnuPG home
# under ~/.stedding/linux-signing, the passphrase protected by Windows' DPAPI for the
# signed-in Windows account (a file only the account can read off Windows). Never in this repository.
#
#   tooling/linux/signing-key.sh create            make the key, once; prints its fingerprint
#   tooling/linux/signing-key.sh fingerprint       the key's fingerprint
#   tooling/linux/signing-key.sh public <file>     the public key, armored, for updates/linux/
#   tooling/linux/signing-key.sh key-include <file>  Chromium's key.include for the packages
#   tooling/linux/signing-key.sh backup <dir>      the secret key (still passphrase-protected),
#                                                  the public key and the revocation certificate,
#                                                  each a file in <dir>. Never the passphrase:
#                                                  it goes elsewhere (the release Mac's Keychain,
#                                                  through passphrase-file and a private folder
#                                                  removed at once), so the folder alone is no key
#   tooling/linux/signing-key.sh gpg <args>...     gpg with the key's home and passphrase
#   tooling/linux/signing-key.sh passphrase-file <file>  the passphrase, for rpmsign
#   tooling/linux/signing-key.sh with-agent <command>...   runs a command that signs through
#                                                  gpg-agent (Flatpak, OSTree), with GNUPGHOME a
#                                                  private copy of the key's home whose agent holds
#                                                  the passphrase, and STEDDING_LINUX_KEY the
#                                                  fingerprint; the copy and its agent end with it
#
# STEDDING_LINUX_KEY_HOME overrides the home.

set -euo pipefail

HOME_DIR="${STEDDING_LINUX_KEY_HOME:-$HOME/.stedding/linux-signing}"
GNUPG="$HOME_DIR/gnupg"
UID_TEXT="Stedding Linux packages <noreply@stedding.dev>"
PS="/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe"

die() { echo "signing-key: $*" >&2; exit 1; }

# DPAPI through Windows PowerShell where WSL can reach it; a file only the user reads elsewhere.
protect() {
  if [ -x "$PS" ]; then
    "$PS" -NoProfile -Command "Add-Type -AssemblyName System.Security; \$b=[Text.Encoding]::UTF8.GetBytes([Console]::In.ReadToEnd().Trim()); [Convert]::ToBase64String([Security.Cryptography.ProtectedData]::Protect(\$b,\$null,'CurrentUser'))" \
      | tr -d '\r' > "$HOME_DIR/passphrase.dpapi"
  else
    umask 077; cat > "$HOME_DIR/passphrase"
  fi
}

passphrase() {
  if [ -s "$HOME_DIR/passphrase.dpapi" ]; then
    "$PS" -NoProfile -Command "Add-Type -AssemblyName System.Security; \$b=[Convert]::FromBase64String('$(cat "$HOME_DIR/passphrase.dpapi")'); [Text.Encoding]::UTF8.GetString([Security.Cryptography.ProtectedData]::Unprotect(\$b,\$null,'CurrentUser'))" | tr -d '\r\n'
  elif [ -s "$HOME_DIR/passphrase" ]; then
    tr -d '\n' < "$HOME_DIR/passphrase"
  else
    die "no passphrase in $HOME_DIR"
  fi
}

run_gpg() {
  local pass
  pass="$(passphrase)" || die "cannot read the passphrase"
  gpg --homedir "$GNUPG" --batch --pinentry-mode loopback --passphrase-fd 3 "$@" 3<<<"$pass"
}

fingerprint() {
  gpg --homedir "$GNUPG" --batch --with-colons --list-secret-keys 2>/dev/null |
    awk -F: '$1 == "fpr" { print $10; exit }'
}

# with-agent's temporary home: its agent stopped and the folder gone. Safe to run twice.
AGENT_HOME=""
drop_agent_home() {
  [ -n "$AGENT_HOME" ] || return 0
  gpgconf --homedir "$AGENT_HOME" --kill gpg-agent 2>/dev/null || true
  rm -rf "$AGENT_HOME"
  AGENT_HOME=""
}

main() {
  local cmd="${1:-}"
  shift || true
  case "$cmd" in
    create)
      [ -z "$(fingerprint 2>/dev/null)" ] || die "a key exists already: $(fingerprint)"
      mkdir -p "$GNUPG" && chmod 700 "$HOME_DIR" "$GNUPG"
      head -c 32 /dev/urandom | base64 | tr -d '\n' | protect
      run_gpg --quick-gen-key "$UID_TEXT" rsa4096 sign 5y >/dev/null 2>&1 || die "gpg could not make the key"
      echo "made $(fingerprint)" ;;
    fingerprint) fingerprint ;;
    public)
      [ -n "${1:-}" ] || die "public <file>"
      gpg --homedir "$GNUPG" --batch --armor --export "$(fingerprint)" > "$1" ;;
    key-include)
      [ -n "${1:-}" ] || die "key-include <file>"
      local fpr created
      fpr="$(fingerprint)"
      created="$(gpg --homedir "$GNUPG" --batch --with-colons --list-keys "$fpr" |
        awk -F: '$1 == "pub" { printf "%08x", $6; exit }')"
      {
        echo "# Stedding (linux X4): its own signing key, written by"
        echo "# tooling/linux/signing-key.sh. Do not edit it by hand."
        echo "#"
        gpg --homedir "$GNUPG" --batch --list-keys --keyid-format none "$fpr" | sed '/^$/d; s/^/# /'
        # The key's bytes as base64 lines, and the CRC-24 of the armour, as
        # Chromium's update_key_include.py writes them for apt.include and rpm.include.
        # shellcheck disable=SC2016  # the program is Python, its $( is literal
        gpg --homedir "$GNUPG" --batch --export "$fpr" | python3 -c '
import base64, sys, textwrap
data = sys.stdin.buffer.read()
crc = 0xB704CE
for byte in data:
    crc ^= byte << 16
    for _ in range(8):
        crc <<= 1
        if crc & 0x1000000:
            crc ^= 0x1864CFB
crc &= 0xFFFFFF
print("PGP_KEY_DATA=$(cat <<KEYDATA")
print("\n".join(textwrap.wrap(base64.b64encode(data).decode(), 64)))
print("KEYDATA")
print(")")
print("PGP_KEY_CHECKSUM=\"=" + base64.b64encode(crc.to_bytes(3, "big")).decode() + "\"")'
        echo
        echo 'PGP_SUBKEYS=""'
        # rpm names the installed key gpg-pubkey-<id>-<created> (rpm 6: the fingerprint
        # for the id); rpm.include looks for both.
        echo "PGP_KEY_FPR_PREFIX=\"$(printf '%s' "${fpr:0:32}" | tr 'A-F' 'a-f')\""
        echo "PGP_KEY_SHORTID=\"$(printf '%s' "${fpr:32:8}" | tr 'A-F' 'a-f')\""
        echo "PGP_KEY_CREATED=\"$created\""
      } > "$1" ;;
    backup)
      local out="${1:-}"; [ -n "$out" ] || die "backup <dir>"
      mkdir -p "$out" && chmod 700 "$out"
      local fpr; fpr="$(fingerprint)"
      run_gpg --armor --export-secret-keys "$fpr" > "$out/stedding-linux-signing.secret.asc"
      gpg --homedir "$GNUPG" --batch --armor --export "$fpr" > "$out/stedding-linux-signing.public.asc"
      cp "$GNUPG/openpgp-revocs.d/$fpr.rev" "$out/stedding-linux-signing.revocation.asc"
      chmod 600 "$out"/*
      echo "backed up $fpr to $out; keep its passphrase apart from it (passphrase-file)" ;;
    gpg) run_gpg "$@" ;;
    passphrase-file)
      # For a tool that runs gpg itself (rpmsign): the passphrase in a file only this user
      # reads, which the caller removes as soon as the tool is done.
      [ -n "${1:-}" ] || die "passphrase-file <file>"
      (umask 077; passphrase > "$1") ;;
    with-agent)
      [ "$#" -gt 0 ] || die "with-agent <command>..."
      local fpr status=0 preset=/usr/lib/gnupg/gpg-preset-passphrase pass
      [ -x "$preset" ] || preset="$(command -v gpg-preset-passphrase || true)"
      [ -n "$preset" ] || die "no gpg-preset-passphrase (the gnupg-agent package)"
      fpr="$(fingerprint)"
      # The copy of the key and the agent holding its passphrase go however the command
      # ends: a Ctrl-C, a dropped session or an error left both behind, and any process
      # of this user could sign as the key until the agent died. The agent forgets the
      # passphrase after six hours in any case, and the revocation certificate is not
      # copied.
      AGENT_HOME="$(mktemp -d)"
      trap 'drop_agent_home' EXIT
      trap 'exit 130' INT
      trap 'exit 143' TERM
      trap 'exit 129' HUP
      chmod 700 "$AGENT_HOME"
      cp -a "$GNUPG/." "$AGENT_HOME/"
      rm -rf "$AGENT_HOME/openpgp-revocs.d"
      printf 'allow-preset-passphrase\ndefault-cache-ttl 21600\nmax-cache-ttl 21600\n' > "$AGENT_HOME/gpg-agent.conf"
      gpgconf --homedir "$AGENT_HOME" --launch gpg-agent
      pass="$(passphrase)" || die "cannot read the passphrase"
      gpg --homedir "$AGENT_HOME" --batch --with-keygrip --with-colons --list-secret-keys "$fpr" |
        awk -F: '$1 == "grp" { print $10 }' | while read -r grip; do
          printf '%s' "$pass" | GNUPGHOME="$AGENT_HOME" "$preset" --preset "$grip"
        done
      GNUPGHOME="$AGENT_HOME" STEDDING_LINUX_KEY="$fpr" "$@" || status=$?
      drop_agent_home
      return "$status" ;;
    *) sed -n '2,22p' "$0"; exit 2 ;;
  esac
}

main "$@"
