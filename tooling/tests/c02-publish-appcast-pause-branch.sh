#!/usr/bin/env bash
# tooling/publish-appcast --pause/--resume --push runs on main alone, as the offer does:
# the feed is read from main, so a pause committed on another branch or a detached HEAD
# never reaches it, and pushing main from there said "pushed" for a pause it did not send.
# tooling/pause-release passes --push straight through.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_appcast_repo "$repo" 0.2.0 0.2.1
git init -q --bare "$WORK/origin.git"
git -C "$repo" config remote.origin.pushurl "$WORK/origin.git"
git -C "$repo" push -q origin main

# Refused from a branch and from a detached HEAD: nothing committed, nothing pushed, the
# feed untouched, and --check says so too.
git -C "$repo" checkout -q -b side
echo "work" > "$repo/work.txt"
git -C "$repo" add work.txt
git -C "$repo" commit -q -m "work on a branch"
side_tip="$(git -C "$repo" rev-parse HEAD)"
for where in side detached; do
  [ "$where" = detached ] && git -C "$repo" checkout -q --detach side
  head="$(git -C "$repo" rev-parse HEAD)"
  remote="$(git -C "$WORK/origin.git" rev-parse main)"
  capture "$WORK/$where-check.out" "$repo/tooling/publish-appcast" --pause 0.2.1 --push --check
  [ "$RC" -ne 0 ] || fail "on $where: --pause --push --check said ready"
  capture "$WORK/$where.out" "$repo/tooling/publish-appcast" --pause 0.2.1 --push
  [ "$RC" -ne 0 ] || fail "on $where: --pause --push exited 0"
  [ "$(git -C "$repo" rev-parse HEAD)" = "$head" ] || fail "on $where: a pause commit was made"
  [ "$(git -C "$WORK/origin.git" rev-parse main)" = "$remote" ] || fail "on $where: origin's main moved"
  [ -z "$(git -C "$repo" status --porcelain -- updates)" ] || fail "on $where: updates/ was changed"
  has "$WORK/$where.out" 'pushed' && fail "on $where: it says pushed"
  git -C "$repo" checkout -q -f side
  git -C "$repo" reset -q --hard "$side_tip"
  git -C "$repo" clean -qfd -- updates
done

# On main the pause is committed and pushed.
git -C "$repo" checkout -q main
capture "$WORK/main.out" "$repo/tooling/publish-appcast" --pause 0.2.1 --push
[ "$RC" -eq 0 ] || fail "on main: --pause --push exited $RC: $(tail -1 "$WORK/main.out")"
[ "$(git -C "$WORK/origin.git" rev-parse main)" = "$(git -C "$repo" rev-parse HEAD)" ] ||
  fail "on main: the pause did not reach origin's main"
finish
