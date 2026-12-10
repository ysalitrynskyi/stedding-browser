#!/usr/bin/env bash
# tooling/publish-release checks the version against GitHub's latest release, and trusts
# only an answer: a failed call (a 5xx, a rate limit, no connection) read as "no latest
# release", which skipped the next-patch rule (PLAN.md decision 28). Only a 404, a
# repository with no release yet, means there is none to compare with.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh publish-release
write_pin "$repo" 150.0.1.1
printf '0.9.1\n' > "$repo/VERSION"
mkdir -p "$repo/docs/release-notes"
printf '# Stedding 0.9.1\n' > "$repo/docs/release-notes/v0.9.1.md"
git -C "$repo" remote add origin https://github.com/test/stedding
git -C "$repo" add -A
git -C "$repo" commit -q -m "0.9.1"
# gh as GitHub answers; $WORK/latest says how the latest release's call goes.
stub gh <<GH
case "\$1 \$2" in
  "auth status") exit 0 ;;
  "repo view") echo WRITE; exit 0 ;;
  "api repos/test/stedding/releases/latest")
    case "\$(cat "$WORK/latest")" in
      502) echo '{"message":"Server Error"}'; echo 'gh: Server Error (HTTP 502)' >&2; exit 1 ;;
      offline) echo 'error connecting to api.github.com' >&2; exit 1 ;;
      404) printf '{"message":"Not Found","status":"404"}'; echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
      *) cat "$WORK/latest"; exit 0 ;;
    esac ;;
esac
exit 1
GH

version_line() { grep -a -E '^  version ' "$WORK/$1.out" | head -1; }
check() {  # <name> <latest>
  printf '%s\n' "$2" > "$WORK/latest"
  capture "$WORK/$1.out" "$repo/tooling/publish-release" --check
}

for answer in 502 offline; do
  check "$answer" "$answer"
  case "$(version_line "$answer")" in
    *MISSING*) ;;
    *) fail "latest release unreadable ($answer): $(version_line "$answer")" ;;
  esac
done
check none 404
case "$(version_line none)" in
  *"no latest release"*) ;;
  *) fail "no release yet (404): $(version_line none)" ;;
esac
check next v0.9.0
case "$(version_line next)" in
  *MISSING*) fail "0.9.1 after v0.9.0: $(version_line next)" ;;
esac
check skip v0.8.5
case "$(version_line skip)" in
  *MISSING*) ;;
  *) fail "0.9.1 after v0.8.5: $(version_line skip)" ;;
esac
finish
