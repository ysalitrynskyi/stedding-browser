#!/usr/bin/env bash
# tooling/sign-release --check printed STEDDING_NOTARY_ARGS as they were, and passed them
# on the signer's command line: an app-specific password given there (--password) was
# shown in the report and readable by any process. The report names only the keychain
# profile now, and a password in the arguments is refused.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh sign-release
write_pin "$repo" 150.0.1.1
export CHROMIUM_ROOT="$WORK/chromium"
out="$CHROMIUM_ROOT/src/out/official"
mkdir -p "$out/Stedding.app" "$out/Stedding Packaging"
touch "$out/Stedding Packaging/sign_chrome.py" "$WORK/profile.provisionprofile"
export STEDDING_SIGN_IDENTITY="Developer ID Application: Test (TEAMID)"
export STEDDING_PROVISION_PROFILE="$WORK/profile.provisionprofile"
stub security <<'EOF'
case "$1" in
  find-identity) echo '  1) 0123456789ABCDEF "Developer ID Application: Test (TEAMID)"' ;;
  cms) echo '<string>TEAMID.dev.stedding.Stedding</string>' ;;
esac
EOF
stub xcrun <<'EOF'
echo /usr/bin/notarytool
EOF

secret=abcd-efgh-ijkl-mnop
n=0
for args in "--apple-id a@example.invalid --password $secret --team-id TEAMID" \
            "--password=$secret"; do
  n=$((n + 1))
  capture "$WORK/check.out" env STEDDING_NOTARY_ARGS="$args" "$repo/tooling/sign-release" official --check
  has "$WORK/check.out" "$secret" && fail "--check with form $n printed the password"
  [ "$RC" -ne 0 ] || fail "--check with a password in form $n said ready"
  # Signing for real stops before the signer runs.
  capture "$WORK/sign.out" env STEDDING_NOTARY_ARGS="$args" "$repo/tooling/sign-release" official
  [ "$RC" -ne 0 ] || fail "signing with a password in form $n went ahead"
  has "$WORK/sign.out" "$secret" && fail "signing with form $n printed the password"
done

# A keychain profile: ready, and named.
capture "$WORK/profile.out" env STEDDING_NOTARY_ARGS="--keychain-profile=stedding-notary" "$repo/tooling/sign-release" official --check
[ "$RC" -eq 0 ] || fail "--check with a keychain profile: exited $RC: $(grep -a 'MISSING\|REFUSED' "$WORK/profile.out" | head -1)"
has "$WORK/profile.out" 'keychain profile stedding-notary' || fail "--check does not name the keychain profile"

# notarytool's -p is --keychain-profile (S-579 T07-02): taken as the profile, not refused
# as a password.
for args in "-p stedding-notary" "--keychain-profile stedding-notary"; do
  capture "$WORK/short.out" env STEDDING_NOTARY_ARGS="$args" "$repo/tooling/sign-release" official --check
  [ "$RC" -eq 0 ] || fail "--check with '$args': exited $RC: $(grep -a 'MISSING\|REFUSED' "$WORK/short.out" | head -1)"
  has "$WORK/short.out" 'keychain profile stedding-notary' || fail "--check with '$args' does not name the profile"
done
finish
