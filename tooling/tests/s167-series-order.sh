#!/usr/bin/env bash
# tooling/series-order: a patch that uses a file or a name only a later patch adds fails
# the check, unless it is listed as known (S-580's cases were found by reading the series
# at the tip; nothing caught the next one). Before it, check-repo had no such check.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" series-order check-repo || finish
mkdir -p "$repo/patches"
: > "$repo/tooling/series-order-known"

# patch NAME, then the patch body on stdin after a header.
patch() {
  { printf 'From 0000000000000000000000000000000000000000 Mon Sep 17 00:00:00 2001\n'
    printf 'Subject: %s\n\nWhy: a test.\nRemovable when: never.\n---\n' "$1"
    cat
  } > "$repo/patches/$1.patch"
}
# new_file PATH LINE...: a diff creating PATH.
new_file() {
  local path="$1"; shift
  printf 'diff --git a/%s b/%s\nnew file mode 100644\n--- /dev/null\n+++ b/%s\n@@ -0,0 +1,%s @@\n' \
    "$path" "$path" "$path" "$#"
  printf '+%s\n' "$@"
}
# change PATH CONTEXT LINE...: a diff adding lines after one context line of PATH.
change() {
  local path="$1" context="$2"; shift 2
  printf 'diff --git a/%s b/%s\n--- a/%s\n+++ b/%s\n@@ -1,1 +1,%s @@\n %s\n' \
    "$path" "$path" "$path" "$path" "$(( $# + 1 ))" "$context"
  printf '+%s\n' "$@"
}

# 0001: a file that includes a header 0002 creates, and a GN list naming its source.
{ new_file chrome/a/user.cc '#include "chrome/a/late.h"' '#include "chrome/a/helper.h"' \
    'void UseThem() {' '  ExistingChromiumCall(1);' '}'
  new_file chrome/a/BUILD.gn 'source_set("a") {' '  sources = [ "user.cc", "late.cc" ]' '}'
  new_file chrome/a/helper.h 'int HelperOnTime(int value);' 'int HelperDefinedLate(int value);'
  new_file chrome/a/helper.cc '#include "chrome/a/helper.h"' 'int HelperOnTime(int value) {' '  return value;' '}'
} | patch 0001-first
# 0002: creates them.
{ new_file chrome/a/late.h 'void LateThing();'
  new_file chrome/a/late.cc '#include "chrome/a/late.h"' 'void LateThing() {}'
} | patch 0002-creates-late
# 0003: calls a function declared in 0001 and defined only in 0005; a TypeScript import
# of a module 0004 creates; and a name a header declares only in 0004.
{ change chrome/a/user.cc 'void UseThem() {' '  HelperOnTime(1);' '  HelperDefinedLate(2);' '  WidgetDeclaredLater();'
  new_file chrome/a/page.ts "import {later} from './later_module.js';"
} | patch 0003-uses-early
{ new_file chrome/a/later_module.ts 'export const later = 1;'
  change chrome/a/helper.h 'int HelperDefinedLate(int value);' 'void WidgetDeclaredLater();'
} | patch 0004-declares
{ change chrome/a/helper.cc '}' 'int HelperDefinedLate(int value) {' '  return value;' '}'
  change chrome/a/helper.cc '}' 'void WidgetDeclaredLater() {}'
} | patch 0005-defines
# A name Chromium already has (in a context line) is not the series': no finding.
{ change chrome/a/user.cc '  ExistingChromiumCall(1);' '  ExistingChromiumCall(2);'
  new_file chrome/a/other.h 'void ExistingChromiumCall(int value);'
} | patch 0006-chromium-name

capture "$WORK/order.out" python3 "$repo/tooling/series-order" --patches "$repo/patches" \
  --known "$repo/tooling/series-order-known"
[ "$RC" -ne 0 ] || fail "series-order passed a series with forward references"
for want in 'include chrome/a/late.h' 'gn chrome/a/late.cc' 'import chrome/a/later_module' \
            'declared WidgetDeclaredLater' 'defined HelperDefinedLate'; do
  kind="${want%% *}" name="${want#* }"
  case "$kind" in
    include) line="0001-first.patch includes $name, which 0002-creates-late.patch creates: 0001 fail" ;;
    gn) line="0001-first.patch lists $name, which 0002-creates-late.patch creates: 0001 fail" ;;
    import) line="0003-uses-early.patch imports $name.ts, which 0004-declares.patch creates: 0003 fail" ;;
    declared) line="0003-uses-early.patch uses $name, declared only in 0004-declares.patch: 0003 fail" ;;
    defined) line="0003-uses-early.patch calls $name, defined only in 0005-defines.patch: 0003 to 0004 fail" ;;
  esac
  grep -q -F "NEW   $line" "$WORK/order.out" || fail "no finding: $line"
done
grep -q 'HelperOnTime\|ExistingChromiumCall\|LateThing' "$WORK/order.out" &&
  fail "a name used in order, or Chromium's own, was reported"

# Every finding listed as known: it passes, and says so. One listed and gone is reported.
{ echo "# known"
  echo "first include chrome/a/late.h"
  echo "first gn chrome/a/late.cc"
  echo "uses-early import chrome/a/later_module.ts"
  echo "uses-early declared WidgetDeclaredLater"
  echo "uses-early defined HelperDefinedLate"
  echo "first include chrome/a/fixed_long_ago.h"
} > "$repo/tooling/series-order-known"
capture "$WORK/known.out" python3 "$repo/tooling/series-order" --patches "$repo/patches" \
  --known "$repo/tooling/series-order-known"
[ "$RC" -eq 0 ] || fail "series-order failed with every finding known: $(grep NEW "$WORK/known.out" | head -1)"
has "$WORK/known.out" '^known +0001-first.patch includes' || fail "a known finding is not reported as known"
has "$WORK/known.out" '^gone +first include chrome/a/fixed_long_ago.h' || fail "a known finding no longer found is not reported"

# check-repo runs it on the repository's own patches/ and series-order-known.
sed -i.bak '/uses-early declared/d' "$repo/tooling/series-order-known"
capture "$WORK/check.out" python3 "$repo/tooling/check-repo" order
[ "$RC" -ne 0 ] || fail "check-repo order passed a forward reference not known"
has "$WORK/check.out" 'WidgetDeclaredLater' || fail "check-repo does not name the new forward reference"
finish
