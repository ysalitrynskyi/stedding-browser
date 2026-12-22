#!/usr/bin/env bash
# A Linux build in WSL sized itself by the memory WSL has, which is its cap and not the PC's:
# on 2026-12-22 it counted 38 GB while a Windows build had left 10, and both slowed to a crawl.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

# shellcheck source=../lib.sh
. "$TOOLING/lib.sh"

meminfo() { printf 'MemTotal: 49283072 kB\nMemFree: %d kB\nMemAvailable: %d kB\n' $(($1 * 1048576)) $(($2 * 1048576)) > "$WORK/meminfo"; }
gives() {
  local got
  got="$(linux_memory_gb "$WORK/meminfo")"
  [ "$got" = "$2" ] || fail "$1: $got GB, not $2"
}

# WSL has 25 GB free and 13 of page cache; what Windows has free decides.
meminfo 25 38
windows_free_gb() { echo 10; }
gives "beside a Windows build" 19
windows_free_gb() { echo 40; }
gives "with the PC to itself" 38
meminfo 30 31
windows_free_gb() { echo 2; }
gives "with nothing left on the PC" 0
# A Linux machine, or a Windows that does not answer.
windows_free_gb() { :; }
gives "without Windows" 31
finish
