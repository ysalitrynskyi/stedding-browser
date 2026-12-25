#!/usr/bin/env bash
# tooling/check-seen-red: a commit that adds a test to a patch, or a tooling test, names
# it on a "Seen red:" (or "Not seen red:") line. A test that only moves, a PRE_ step, a
# DISABLED_ test and a commit from before the rule need none. TST-24 of
# docs/history/plan-2026-09-26.md.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" check-seen-red || finish
mkdir -p "$repo/patches" "$repo/tooling/tests"
patch_with() { # patch_with FILE LINE...: a patch file whose added lines are LINE...
  local f="$repo/patches/$1"
  shift
  { printf 'From 1 Mon Sep 17 00:00:00 2001\n--- a/x_unittest.cc\n+++ b/x_unittest.cc\n@@ -1,0 +1,9 @@\n'
    printf '+%s\n' "$@"; } > "$f"
}
commit_at() { # commit_at DATE MESSAGE
  git -C "$repo" add -A
  GIT_COMMITTER_DATE="$1T12:00:00" GIT_AUTHOR_DATE="$1T12:00:00" git -C "$repo" commit -q -m "$2"
}
check() { capture "$WORK/$1.out" bash -c "cd '$repo' && python3 tooling/check-seen-red '$2'"; }

patch_with 0001-a.patch 'TEST_F(OldTest, Stays) {' '}'
commit_at 2026-12-01 "the series"
base="$(git -C "$repo" rev-parse HEAD)"

# Before the rule: not read.
patch_with 0001-a.patch 'TEST_F(OldTest, Stays) {' '}' 'TEST(EarlyTest, Unnamed) {' '}'
commit_at 2026-12-05 "a test from before the rule"

# After it, with no footer: the two new tests are named, the others are not.
patch_with 0001-a.patch 'TEST_F(OldTest, Stays) {' '}' 'TEST(EarlyTest, Unnamed) {' '}' \
  'TEST_F(FooTest, Bar) {' '}' 'IN_PROC_BROWSER_TEST_F(AVeryLongSuiteNameTest,' \
  '                       ALongNameOnTheNextLine) {' '}' 'IN_PROC_BROWSER_TEST_F(ChainTest, PRE_Step) {' \
  'TEST_F(FooTest, DISABLED_Render) {'
printf 'echo\n' > "$repo/tooling/tests/s999-new-check.sh"
commit_at 2026-12-12 "new tests, no footer"
check missing "$base..HEAD"
[ "$RC" -eq 1 ] || fail "new tests without a Seen red line passed (exit $RC)"
for name in 'FooTest\.Bar' 'AVeryLongSuiteNameTest\.ALongNameOnTheNextLine' 's999-new-check'; do
  has "$WORK/missing.out" "$name is new" || fail "$name is not reported"
done
for name in OldTest EarlyTest PRE_Step DISABLED_Render ChainTest; do
  has "$WORK/missing.out" "$name" && fail "$name is reported, and needs no line"
done

# A test moved from one patch to another needs no line.
git -C "$repo" reset -q --hard "$base"
patch_with 0001-a.patch '}'
patch_with 0002-b.patch 'TEST_F(OldTest, Stays) {' '}'
commit_at 2026-12-12 "move a test to the next patch"
check moved "$base..HEAD"
[ "$RC" -eq 0 ] || fail "a moved test was taken for a new one: $(head -2 "$WORK/moved.out")"

# A later patch that re-wraps an old test's first line takes the old form out and puts the
# new one in: no new test. A patch that takes one test out and brings another names that one.
rewrap="$repo/patches/0003-c.patch"
printf 'From 1 Mon Sep 17 00:00:00 2001\n--- a/x_unittest.cc\n+++ b/x_unittest.cc\n@@ -1,2 +1,1 @@\n%s\n%s\n%s\n' \
  '-TEST_F(OldTest,' '-       Stays) {' '+TEST_F(OldTest, Stays) {' > "$rewrap"
commit_at 2026-12-12 "re-wrap a test's first line in a later patch"
check rewrapped "HEAD~1..HEAD"
[ "$RC" -eq 0 ] || fail "a re-wrapped test was taken for a new one: $(head -2 "$WORK/rewrapped.out")"
printf '%s\n' '-TEST_F(OldTest, Goes) {' '+TEST_F(OldTest, Comes) {' >> "$rewrap"
commit_at 2026-12-12 "one test out, another in"
check swapped "HEAD~1..HEAD"
if ! { [ "$RC" -eq 1 ] && has "$WORK/swapped.out" 'OldTest\.Comes is new' &&
  ! has "$WORK/swapped.out" 'OldTest\.Goes'; }; then
  fail "one test out and another in: $(head -2 "$WORK/swapped.out")"
fi
git -C "$repo" reset -q --hard HEAD~2

# The footers: one test seen red, one not, with the reason.
patch_with 0002-b.patch 'TEST_F(OldTest, Stays) {' '}' 'TEST_F(FooTest, Bar) {' '}' \
  'IN_PROC_BROWSER_TEST_F(ShotTest, TheCaptureMatches) {'
commit_at 2026-12-12 "$(printf 'two tests\n\nSeen red: FooTest.Bar: the fix taken out (release, Mac): failure at x_unittest.cc:7\nNot seen red: ShotTest.TheCaptureMatches: it only renders')"
check named "$base..HEAD"
[ "$RC" -eq 0 ] || fail "tests named on Seen red lines were refused: $(head -2 "$WORK/named.out")"

# A tooling test named by its file's path, as by its bare name.
mkdir -p "$repo/tooling/tests"
printf 'echo\n' > "$repo/tooling/tests/s998-by-path.sh"
commit_at 2026-12-12 "$(printf 'a tooling test\n\nSeen red: tooling/tests/s998-by-path.sh: the script before the fix')"
check by-path "HEAD~1..HEAD"
[ "$RC" -eq 0 ] || fail "a tooling test named by its path was refused: $(head -2 "$WORK/by-path.out")"

# A footer naming another test does not cover this one.
patch_with 0002-b.patch 'TEST_F(OldTest, Stays) {' '}' 'TEST_F(FooTest, Bar) {' '}' \
  'IN_PROC_BROWSER_TEST_F(ShotTest, TheCaptureMatches) {' 'TEST_F(FooTest, Qux) {'
commit_at 2026-12-12 "$(printf 'one more\n\nSeen red: FooTest.Bar: again')"
check other "HEAD~1..HEAD"
if ! { [ "$RC" -eq 1 ] && has "$WORK/other.out" 'FooTest\.Qux is new'; }; then
  fail "a footer for another test covered FooTest.Qux"
fi
finish
