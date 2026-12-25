#!/usr/bin/env bash
# tooling/seen-red on the Mac: a diff that breaks the code goes in, the test must fail,
# the diff comes out (other edits to the same file stay) and the test must pass. A diff
# that breaks nothing the test sees is reported NOT RED; a build running on the checkout,
# a diff that does not apply and a failed build each stop the run with the checkout as it
# was. With --any (a mutation pass) a mutant is killed when any test of the suite fails.
# A file that is not back as it was after the diffs come out stops the run, named.
# TST-24 of docs/history/plan-2026-09-26.md.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh seen-red || finish
write_pin "$repo" 150.0.1.1
export CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
make_repo "$src"
printf 'int Answer() {\n  return 42;\n}\n\nint Other() {\n  return 1;\n}\n' > "$src/code.cc"
git -C "$src" add code.cc
git -C "$src" commit -q -m code
# Someone else's edit, uncommitted, in the same file: it must survive every run.
sed -i.bak 's/return 1;/return 2;/' "$src/code.cc" && rm -f "$src/code.cc.bak"
cp "$src/code.cc" "$WORK/code.before"

# The build: fails when the code holds BUILD_BREAK.
cat > "$repo/tooling/build-chromium" <<EOF
#!/usr/bin/env bash
echo "build \$*" >> "$WORK/builds.log"
grep -q BUILD_BREAK "$src/code.cc" && { echo "error: it does not compile"; exit 1; }
mkdir -p "$src/out/release"
exit 0
EOF
chmod +x "$repo/tooling/build-chromium"
# unit_tests: FooTest.Bar fails while Answer() does not return 42; FooTest.Baz always passes.
mkdir -p "$src/out/release"
cat > "$WORK/unit_tests" <<EOF
#!/usr/bin/env bash
filter="" out=""
for a in "\$@"; do
  case "\$a" in
    --gtest_list_tests) list=1 ;;
    --gtest_filter=*) filter="\${a#*=}" ;;
    --test-launcher-summary-output=*) out="\${a#*=}" ;;
  esac
done
if [ "\${list:-0}" = 1 ]; then
  printf 'FooTest.\n'
  for t in \$(printf '%s' "\$filter" | tr ':' ' '); do printf '  %s\n' "\${t#FooTest.}"; done
  exit 0
fi
status=SUCCESS
grep -q 'return 42;' "$src/code.cc" || status=FAILURE
printf '{"per_iteration_data": [{"FooTest.Bar": [{"status": "%s", "output_snippet": "../../code_unittest.cc:7: Failure\\\\nValue of: Answer() == 42\\\\n"}], "FooTest.Baz": [{"status": "SUCCESS", "output_snippet": ""}]}]}' "\$status" > "\$out"
[ "\$status" = SUCCESS ]
EOF
chmod +x "$WORK/unit_tests"
ln -sf "$WORK/unit_tests" "$src/out/release/unit_tests"

diff_of() { # diff_of NAME FROM TO: a diff of code.cc replacing FROM with TO
  ( cd "$src" && sed "s/$2/$3/" code.cc > "$WORK/new.cc" &&
    diff -u --label a/code.cc --label b/code.cc code.cc "$WORK/new.cc" > "$WORK/$1.diff" ) || true
}
same_code() { cmp -s "$src/code.cc" "$WORK/code.before"; }

# 1. The fix taken out: red, then green, and the other edit is still there.
diff_of breaks 'return 42;' 'return 41;'
capture "$WORK/1.out" "$repo/tooling/seen-red" --unit FooTest.Bar "$WORK/breaks.diff"
[ "$RC" -eq 0 ] || fail "a diff that breaks the test was not seen red, then green: $(tail -3 "$WORK/1.out")"
has "$WORK/1.out" '^Seen red: FooTest\.Bar: breaks\.diff: failure: \.\./\.\./code_unittest\.cc:7: Failure Value of: Answer\(\) == 42' ||
  fail "no Seen red line with the failure: $(grep -v '==>' "$WORK/1.out" | head -3)"
same_code || fail "the checkout is not as it was after a red-then-green run"
[ "$(grep -c '^build' "$WORK/builds.log")" -eq 2 ] || fail "not one build red and one green"

# 2. A diff the test does not see: NOT RED, exit 1, the checkout as it was.
diff_of misses 'return 2;' 'return 3;'
capture "$WORK/2.out" "$repo/tooling/seen-red" --unit FooTest.Bar "$WORK/misses.diff"
[ "$RC" -eq 1 ] || fail "a test that passed with the code broken was not refused (exit $RC)"
has "$WORK/2.out" '^NOT RED: FooTest\.Bar passed with misses\.diff in' || fail "NOT RED is not said"
same_code || fail "the checkout is not as it was after a run that was not red"

# 3. A build running on the checkout: nothing changes.
mkdir -p "$src/out/release/.stedding-build.lock.d"
: > "$WORK/builds.log"
capture "$WORK/3.out" "$repo/tooling/seen-red" --unit FooTest.Bar "$WORK/breaks.diff"
[ "$RC" -eq 2 ] || fail "seen-red ran beside a build (exit $RC)"
has "$WORK/3.out" 'a build of out/release is running' || fail "the running build is not named"
same_code || fail "the checkout changed under a running build"
[ ! -s "$WORK/builds.log" ] || fail "a build started beside a running one"
rmdir "$src/out/release/.stedding-build.lock.d"

# 4. A diff that does not apply: nothing changes.
printf -- '--- a/code.cc\n+++ b/code.cc\n@@ -1,3 +1,3 @@\n int Nothing() {\n-  return 7;\n+  return 8;\n }\n' > "$WORK/stale.diff"
capture "$WORK/4.out" "$repo/tooling/seen-red" --unit FooTest.Bar "$WORK/breaks.diff" "$WORK/stale.diff"
[ "$RC" -eq 2 ] || fail "a diff that does not apply did not stop the run (exit $RC)"
has "$WORK/4.out" 'stale\.diff does not apply' || fail "the diff that does not apply is not named"
same_code || fail "a diff went in although another did not apply"

# 4b. A diff whose files stand under a/, as `git diff -R` writes them: refused before
# anything goes in, with the way to write it. It died of an unbound variable, and with exit 0, before.
sed -e 's|^--- a/|--- b/|' -e 's|^+++ b/|+++ a/|' "$WORK/breaks.diff" > "$WORK/turned.diff"
capture "$WORK/4b.out" "$repo/tooling/seen-red" --unit FooTest.Bar "$WORK/turned.diff"
[ "$RC" -eq 2 ] || fail "a diff with its prefixes turned round did not stop the run (exit $RC)"
has "$WORK/4b.out" 'turned\.diff names no file after' || fail "the turned diff is not named: $(tail -1 "$WORK/4b.out")"
same_code || fail "a turned diff went in"

# 5. The build fails with the diffs in: they come out.
diff_of nobuild 'return 42;' 'BUILD_BREAK'
capture "$WORK/5.out" "$repo/tooling/seen-red" --unit FooTest.Bar "$WORK/nobuild.diff"
[ "$RC" -eq 2 ] || fail "a failed build did not stop the run (exit $RC)"
same_code || fail "the diff stayed in after the build failed"

# 6. A mutation pass (--any): a suite, one of whose tests fails, kills the mutant; one
# where every test passes lets it survive.
capture "$WORK/6.out" "$repo/tooling/seen-red" --any --no-green --unit 'FooTest.Bar:FooTest.Baz' "$WORK/breaks.diff"
if ! { [ "$RC" -eq 0 ] && has "$WORK/6.out" '^Killed: breaks\.diff: FooTest\.Bar: failure'; }; then
  fail "a mutant a test noticed was not killed: $(grep -v '==>' "$WORK/6.out" | head -2)"
fi
capture "$WORK/7.out" "$repo/tooling/seen-red" --any --no-green --unit 'FooTest.Bar:FooTest.Baz' "$WORK/misses.diff"
if ! { [ "$RC" -eq 1 ] && has "$WORK/7.out" '^Survived: misses\.diff: all 2 tests passed'; }; then
  fail "a mutant no test noticed was not reported as surviving: $(grep -v '==>' "$WORK/7.out" | head -2)"
fi
same_code || fail "the checkout is not as it was after the mutation pass"

# 7. A browser test on the Mac waits for 300 s of quiet, read from ioreg, whose output
# goes on long past the idle line: the read must not die of SIGPIPE under pipefail (it
# did, exit 141, before any diff went in).
stub_mac_uname
stub ioreg <<'EOF2'
printf '  |   "HIDIdleTime" = 900000000000\n'
yes '  |   "Other" = 1' | head -n 200000
EOF2
ln -sf "$WORK/unit_tests" "$src/out/release/stedding_browser_tests"
capture "$WORK/9.out" "$repo/tooling/seen-red" --browser FooTest.Bar "$WORK/breaks.diff"
[ "$RC" -eq 0 ] || fail "a browser test after 900 s of quiet was not seen red, then green (exit $RC): $(tail -2 "$WORK/9.out")"
has "$WORK/9.out" '^Seen red: FooTest\.Bar: breaks\.diff:' || fail "no Seen red line for the browser test"
same_code || fail "the checkout is not as it was after the browser run"
rm -f "$STUBS/ioreg" "$STUBS/uname"

# 8. Someone changes the file while the diff is in (a fold, an editor): the diff comes
# out, but the file is not as it was, and the run stops saying so.
cat > "$repo/tooling/build-chromium" <<EOF
#!/usr/bin/env bash
printf '// changed during the run\\n' >> "$src/code.cc"
exit 0
EOF
capture "$WORK/8.out" "$repo/tooling/seen-red" --unit FooTest.Bar "$WORK/breaks.diff"
[ "$RC" -eq 2 ] || fail "a file changed while the diff was in did not stop the run (exit $RC)"
has "$WORK/8.out" 'A FILE IS NOT AS IT WAS: code\.cc' || fail "the changed file is not named"
finish
