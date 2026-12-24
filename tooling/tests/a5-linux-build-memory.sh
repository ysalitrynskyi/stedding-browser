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

# What a minute of a running build says about its job count, and the count that fits.
# says WANT WHAT JOBS COMPILERS OWN_GB
says() {
  local got
  got="$(linux_job_pressure "$3" "$4" 32 "$5" "$WORK/meminfo")" || got="an error"
  [ "$got" = "$1" ] || fail "$2: '$got', not '$1'"
}
meminfo 1 1
says "low 9" "no memory left" 18 18 16
says "low 4" "no memory left, and little of it the build's" 18 18 2
says "" "four jobs cannot be fewer" 4 4 3
says "" "no memory left, with links alone that fewer jobs would not stop" 18 5 16
meminfo 14 14
says "" "the count that fits" 26 26 14
says "high 30" "the other build ended" 6 6 16
says "" "only links left" 6 2 16
# WSL has 30 GB, and the PC under it none, then 40.
meminfo 29 30
# shellcheck disable=SC2329  # linux_memory_gb calls it
windows_free_gb() { echo 0; }
says "low 8" "a Windows build took the PC's memory" 20 20 8
# shellcheck disable=SC2329  # linux_memory_gb calls it
windows_free_gb() { echo 40; }
says "high 32" "the Windows build ended" 5 5 4
finish
