#!/usr/bin/env bash
# Shared environment for Stedding tooling. Source this; do not execute it.
#
# Layout (all paths overridable by environment variable):
#
#   $STEDDING_ROOT        this repository            (default: parent of tooling/)
#   $DEPOT_TOOLS_DIR      Chromium's depot_tools     (default: ~/depot_tools)
#   $CHROMIUM_ROOT        gclient checkout root      (default: ~/chromium)
#   $CHROMIUM_SRC         Chromium source tree       (default: $CHROMIUM_ROOT/src)
#   $GIT_CACHE_PATH       depot_tools git cache      (default: $CHROMIUM_ROOT-git-cache)
#
# The Chromium tree lives OUTSIDE this repository and is never committed here.

set -euo pipefail

STEDDING_ROOT="${STEDDING_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

# A checkout that is not in the default location has to stay found. Requiring
# CHROMIUM_ROOT=... on the front of every command is a trap: sync-chromium would use
# the override and build-chromium, run without it, would look somewhere else entirely
# and report that there is no checkout. So the first successful sync records the
# location here, and every later command picks it up.
#
# Precedence: environment beats the recorded value, which beats the default.
# The file is local state, not configuration to be committed.
STEDDING_LOCAL="$STEDDING_ROOT/.stedding-local"
if [ -z "${CHROMIUM_ROOT:-}" ] && [ -f "$STEDDING_LOCAL" ]; then
  # Parsed, never sourced. Sourcing it executes it: a path with a space in it made
  # bash read the remainder as a command and run it, and any other line in the file
  # would run outright. This reads one key and takes its value verbatim, spaces and
  # all, with no expansion of anything the file contains.
  CHROMIUM_ROOT="$(sed -n 's/^CHROMIUM_ROOT=//p' "$STEDDING_LOCAL" | tail -1)"
  [ -n "$CHROMIUM_ROOT" ] || warn_pending_local="$STEDDING_LOCAL names no CHROMIUM_ROOT; using the default"
fi

DEPOT_TOOLS_DIR="${DEPOT_TOOLS_DIR:-$HOME/depot_tools}"
CHROMIUM_ROOT="${CHROMIUM_ROOT:-$HOME/chromium}"
CHROMIUM_SRC="${CHROMIUM_SRC:-$CHROMIUM_ROOT/src}"

# depot_tools' git cache is not an optimisation here, it is the only route that works.
# Cloning chromium/src over the git protocol stalls for a very long time in the
# server-side ref advertisement; the cache bootstraps from a prepackaged bundle on
# Google Storage over plain HTTP instead. gclient picks this up for every dependency
# as well, so it is set for all tooling rather than in one script.
# See docs/dev/BUILD.md, "Known failure modes".
# Beside the checkout, not in it: from 2026-11-09 gclient refuses a cache inside its root,
# where a dependency could commit a fake mirror (docs/HANDOFF.md, trap 146).
GIT_CACHE_PATH="${GIT_CACHE_PATH:-${CHROMIUM_ROOT%/}-git-cache}"

export STEDDING_ROOT DEPOT_TOOLS_DIR CHROMIUM_ROOT CHROMIUM_SRC GIT_CACHE_PATH

# chromium-version is data, not code; shellcheck cannot resolve the runtime path.
# shellcheck disable=SC1091
. "$STEDDING_ROOT/tooling/chromium-version"
export CHROMIUM_TAG CHROMIUM_MILESTONE CHROMIUM_COMMIT CHROMIUM_CHANNEL CHROMIUM_PIN_DATE

# Upstream source of truth.
CHROMIUM_URL="https://chromium.googlesource.com/chromium/src.git"
export CHROMIUM_URL

# Path the git cache uses for a given repository URL.
git_cache_dir() {
  git cache exists --cache-dir "$GIT_CACHE_PATH" "$1" 2>/dev/null
}

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*" >&2; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

# The website reads the releases when it is built (stedding.dev's src/lib/release.mjs). A
# step that adds files to a release starts the site's Rebuild workflow, as publish-release
# does, so its download section offers them now, not at the next six-hourly build. The
# files are out by then, so a failure only warns. $1: the release repository, owner/name.
rebuild_site() {
  local owner="${1%%/*}"
  if gh workflow run rebuild.yml --repo "$owner/stedding.dev" >/dev/null 2>&1; then
    log "website: rebuild started ($owner/stedding.dev)"
  else
    warn "website: could not start its rebuild; gh workflow run rebuild.yml -R $owner/stedding.dev"
  fi
}

[ -n "${warn_pending_local:-}" ] && warn "$warn_pending_local"
unset warn_pending_local

# Makes a draft release public: publish_draft REPO TAG [flag of `gh release edit`]... The edit
# can arrive while its answer is lost, so GitHub is asked how the release stands, and the edit is
# sent again only while it is a draft (BACKLOG S-766).
publish_draft() {
  local repo="$1" tag="$2" try
  shift 2
  for try in 1 2 3 4 5; do
    [ "$try" -eq 1 ] || sleep "$((${STEDDING_UPLOAD_WAIT_S:-5} * (try - 1)))"
    gh release edit "$tag" --repo "$repo" --draft=false "$@" >/dev/null && return 0
    [ "$(gh release view "$tag" --repo "$repo" --json isDraft --jq .isDraft 2>/dev/null)" != false ] || return 0
    warn "$tag is not public yet: try $try of 5 failed"
  done
  return 1
}

# Put depot_tools first on PATH. Chromium's build requires its bundled python,
# ninja, gn and git wrappers to shadow any system copies.
add_depot_tools_to_path() {
  [ -d "$DEPOT_TOOLS_DIR" ] || die "depot_tools not found at $DEPOT_TOOLS_DIR — run tooling/bootstrap-depot-tools"
  case ":$PATH:" in
    *":$DEPOT_TOOLS_DIR:"*) ;;
    *) PATH="$DEPOT_TOOLS_DIR:$PATH" ;;
  esac
  export PATH
}

# Locate the browser bundle in an output directory. Branding renames it — that is the
# point of branding — so it cannot be assumed to be Chromium.app. Helper bundles sit
# beside it and must not be matched.
find_app_bundle() {
  local out_dir="$1" app=""
  for candidate in "$out_dir"/*.app; do
    [ -d "$candidate" ] || continue
    case "$(basename "$candidate")" in
      *" Helper"*|*Helper*.app) continue ;;
    esac
    app="$candidate"
  done
  [ -n "$app" ] && printf '%s' "$app"
}

# Free space in GB on the volume holding $1. On macOS it is what Finder shows:
# the free blocks plus the purgeable space (caches, iCloud files kept on the
# Mac, local snapshots) that the system clears as soon as a write needs it. df
# counts the free blocks alone, and on 2026-10-26 it read 19 GB where Finder
# showed 67 GB, refusing an incremental build that had room to spare.
free_gb() {
  local bytes=""
  if [ "$(uname -s)" = Darwin ] && [ -e "$1" ]; then
    bytes="$(osascript -l JavaScript -e 'function run(argv) {
      ObjC.import("Foundation");
      var value = Ref();
      $.NSURL.fileURLWithPath(argv[0]).getResourceValueForKeyError(
          value, $.NSURLVolumeAvailableCapacityForImportantUsageKey, null);
      return ObjC.unwrap(value[0]);
    }' "$1" 2>/dev/null)"
  fi
  case "$bytes" in
    ''|*[!0-9]*) df -Pk "$1" | awk 'NR==2 { printf "%d", $4 / 1024 / 1024 }' ;;
    *) awk -v b="$bytes" 'BEGIN { printf "%d", b / 1024 / 1024 / 1024 }' ;;
  esac
}

require_free_gb() {
  local path="$1" need="$2" have
  mkdir -p "$path"
  have="$(free_gb "$path")"
  if [ "$have" -lt "$need" ]; then
    die "need ${need} GB free on the volume holding $path, have ${have} GB"
  fi
  log "disk check: ${have} GB free on the volume holding $path (need ${need} GB)"
}

# Chromium's TypeScript build resolves modules the way node does: by walking up
# parent directories looking for node_modules. A stray node_modules ABOVE the
# checkout therefore leaks its @types into the build, and ts_library.py fails with
# "Undeclared dependencies to definition files" naming packages nobody asked for.
#
# The failure arrives after the whole checkout has been made and several minutes into
# a build, and names the packages rather than the cause, so it is checked here instead.
require_no_ancestor_node_modules() {
  local path="$1" dir found=""
  dir="$(cd "$path" 2>/dev/null && pwd || echo "$path")"
  # The checkout root counts too: node resolution starts there, not at its parent.
  [ -e "$dir/node_modules" ] && found="$dir/node_modules"
  while [ "$dir" != "/" ] && [ -n "$dir" ]; do
    dir="$(dirname "$dir")"
    [ -e "$dir/node_modules" ] && found="$dir/node_modules"
  done
  [ -z "$found" ] && return 0
  die "found $found

     Chromium's TypeScript build walks up parent directories looking for
     node_modules, so this directory's @types leak into the build and it fails
     with 'Undeclared dependencies to definition files'.

     Put the checkout somewhere with no node_modules in any ancestor directory:

         CHROMIUM_ROOT=/Users/Shared/chromium tooling/sync-chromium

     Deleting the offending node_modules also works, but it is not ours to delete."
}

# The paths in the checkout that the tooling changes on purpose and makes again, as an
# extended regular expression over repository paths: tooling/apply-branding's assets (its
# ASSETS map), the string tables and translations tooling/brand/product_name.py rewrites
# (its TABLES; tooling/tests/s167-branding-hint.sh holds both to this), and chrome/VERSION,
# where tooling/win/build.ps1 and, on Linux, tooling/build-chromium write the product's
# version. None of them belongs in the patch series.
BRANDING_PATHS_ERE='^(chrome/app/theme/(chromium|default_[0-9]+_percent/chromium)/|chrome/VERSION$|chrome/app/chromium_strings\.grd$|chrome/app/settings_chromium_strings\.grdp$|chrome/app/resources/chromium_strings_[^/]*\.xtb$|components/components_chromium_strings\.grd$|components/strings/components_chromium_strings_[^/]*\.xtb$|extensions/strings/extensions_chromium_strings\.grdp$|extensions/strings/extensions_strings_[^/]*\.xtb$|chrome/app/password_manager_ui_strings\.grdp$|chrome/app/resources/generated_resources_[^/]*\.xtb$|components/(autofill_payments|autofill|management|new_or_sad_tab|page_info|password_manager|reset_password|search_engine_choice|security_interstitials|ssl_errors)_strings\.grdp$|components/privacy_sandbox_strings\.grd$|components/strings/(components|privacy_sandbox)_strings_[^/]*\.xtb$|components/omnibox/browser/vector_icons/chrome_product\.icon$|components/vector_icons/chromium/product_refresh\.icon$|ui/webui/resources/images/chrome_logo_dark\.svg$|ui/resources/default_[0-9]+_percent/common/default_favicon[^/]*\.png$|chrome/app/theme/default_[0-9]+_percent/common/favicon_ntp\.png$)'

# shipping_config PLATFORM: the configuration that platform's released image is built
# with, from tooling/shipping-config (ADR 0044); nothing when the platform has none.
shipping_config() {
  awk -v p="$1" '$1 == p { print $2; exit }' "$STEDDING_ROOT/tooling/shipping-config" 2>/dev/null || true
}

# What a build was made from, kept beside it: out/<config>/.stedding-built-<target> holds
# the tree of the checkout's HEAD when <target> was last built there, or "changed" when
# the checkout held uncommitted work or moved during the build. The packagers compare it
# with patches/series.tree, so a build from before the last fixes cannot be packaged
# under a commit that has them (the version is the same: only the tree tells them apart).
# tooling/win/build.ps1 and package-installer.ps1 write and read the same file.
#
# built_clear OUT TREE TARGET...: before a build: forget TARGET's record, and every record
# of another tree, since this build may change what it stands for.
built_clear() {
  local out="$1" tree="$2" target file
  shift 2
  for target in "$@"; do rm -f "$out/.stedding-built-${target//[^A-Za-z0-9_.-]/_}"; done
  for file in "$out"/.stedding-built-*; do
    [ -f "$file" ] || continue
    [ "$(cat "$file")" = "$tree" ] || rm -f "$file"
  done
}
# built_write OUT TREE TARGET...: after a build that succeeded.
built_write() {
  local out="$1" tree="$2" target
  shift 2
  for target in "$@"; do printf '%s\n' "$tree" > "$out/.stedding-built-${target//[^A-Za-z0-9_.-]/_}"; done
}
# built_tree SRC: the tree a build of the checkout at SRC is made from now, or "changed".
built_tree() {
  local changed
  changed="$(unbranded_changes "$1")" || return 1
  if [ -n "$changed" ]; then echo changed; else git -C "$1" rev-parse 'HEAD^{tree}'; fi
}
# series_tree: the tree this commit's patches/ make over their base.
series_tree() {
  git -C "$STEDDING_ROOT" show HEAD:patches/series.tree 2>/dev/null | sed -n 's/^tree //p' | tail -1
}
# require_built_from_series FILE WHAT AGAIN: stop unless FILE, the record beside a build,
# names the tree of this commit's series.
require_built_from_series() {
  local have want
  want="$(series_tree)"
  [ -n "$want" ] || die "patches/series.tree names no tree at this commit; export the series (tooling/update-patches)"
  have="$(cat "$1" 2>/dev/null || true)"
  case "$have" in
    "$want") return 0 ;;
    "") die "nothing says which tree $2 was built from (no $(basename "$1") beside it).
     $3" ;;
    changed) die "$2 was built from a checkout with uncommitted changes, or one that changed during the build.
     $3" ;;
    *) die "$2 was built from tree ${have:0:12}, and this commit's series is ${want:0:12}: it is another build, without these patches.
     $3" ;;
  esac
}

# build_record IMAGE PLATFORM CONFIG SIGNING: write IMAGE.build, the build an image was
# made from, which tooling/publish-release checks before it publishes the image: the
# version the build was made for (out/<config>/args.gn), the configuration, the commit
# and the series (the tree of patches/) it was packaged at, the tree it was built from
# (the packager has held it to that series), and how the app is signed.
build_record() {
  local image="$1" platform="$2" config="$3" signing="$4"
  {
    echo "# Written by tooling/package-dmg or tooling/win/package-installer.ps1 (ADR 0044)."
    echo "version=$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
    echo "platform=$platform"
    echo "config=$config"
    echo "commit=$(git -C "$STEDDING_ROOT" rev-parse HEAD)"
    echo "patches=$(git -C "$STEDDING_ROOT" rev-parse HEAD:patches 2>/dev/null || echo none)"
    echo "tree=$(series_tree)"
    echo "signing=$signing"
  } > "$image.build"
}

# built_version OUT: the stedding_version the build in OUT was configured with.
built_version() {
  sed -n 's/^stedding_version *= *"\(.*\)".*/\1/p' "$1/args.gn" 2>/dev/null | tail -1
}

# The tracked files of the checkout at $1 that differ from its HEAD, one per line, less
# the branding paths above. What is left is somebody's work. Nothing for a checkout with
# no commit or no index yet: an empty repository before its first fetch, or a clone made
# with --no-checkout, where every file reads as deleted.
unbranded_changes() {
  local src="$1" changed
  [ -f "$src/.git/index" ] || return 0
  git -C "$src" rev-parse -q --verify 'HEAD^{commit}' >/dev/null || return 0
  changed="$(git -C "$src" -c core.quotePath=false diff --name-only --no-renames \
               --ignore-submodules=all HEAD --)" ||
    die "git could not compare the checkout at $src with its HEAD"
  [ -n "$changed" ] || return 0
  printf '%s\n' "$changed" | grep -v -E "$BRANDING_PATHS_ERE" || true
}

# Record where the checkout actually lives, so later commands do not need the override.
# Only CHROMIUM_ROOT is written: .stedding-local also names the Windows PC (STEDDING_PC_*),
# and on 2026-12-16 a pin move wrote the file afresh and lost those keys.
remember_chromium_root() {
  local target="$STEDDING_ROOT/.stedding-local" kept=""
  # Persist an absolute path. A relative one resolves against whatever directory the
  # next command happens to start in, which is not the one it was recorded from.
  CHROMIUM_ROOT="$(cd "$CHROMIUM_ROOT" 2>/dev/null && pwd || printf '%s' "$CHROMIUM_ROOT")"
  if [ -f "$target" ]; then
    kept="$(grep -v -e '^CHROMIUM_ROOT=' -e '^# Written by tooling/sync-chromium' \
      -e '^# Delete this file to go back' -e '^# Without CHROMIUM_ROOT' "$target" || true)"
  fi
  if [ "$CHROMIUM_ROOT" = "$HOME/chromium" ]; then
    if [ -n "$kept" ]; then printf '%s\n' "$kept" > "$target"; else rm -f "$target"; fi
    return 0
  fi
  {
    echo "# Written by tooling/sync-chromium. Local state, not committed."
    echo "# Without CHROMIUM_ROOT here, the checkout is the default one (~/chromium)."
    echo "CHROMIUM_ROOT=$CHROMIUM_ROOT"
    [ -z "$kept" ] || printf '%s\n' "$kept"
  } > "$target"
  log "recorded CHROMIUM_ROOT=$CHROMIUM_ROOT in .stedding-local"
  log "later commands will find the checkout without the override"
}

require_macos_arm64() {
  [ "$(uname -s)" = "Darwin" ] || die "this script currently supports macOS only (got $(uname -s))"
  [ "$(uname -m)" = "arm64" ]  || die "this script currently supports arm64 only (got $(uname -m))"
}

# Git for Windows' bash, where the Windows port's tooling runs (docs/features/windows.md).
is_windows() {
  case "$(uname -s)" in
    MINGW*|MSYS*) return 0 ;;
    *)            return 1 ;;
  esac
}

# Linux on x86_64: the trial Linux build, in WSL2 on the Windows PC (BACKLOG S-216;
# docs/HANDOFF.md, "The Linux build"). Not a shipped platform (ADR 0006).
# Whether a line of standard input matches, with grep's own options: `cmd | matches 'text'`.
# Not `cmd | grep -q`: that stops reading at the first match, a command with more to say dies
# writing it (SIGPIPE), and pipefail turns the match into "no" now and then. A GNU grep whose
# output is /dev/null stops early too, so the count is read.
matches() {
  local count
  count="$(grep -c "$@")" || true
  [ "${count:-0}" -gt 0 ]
}

is_linux() {
  [ "$(uname -s)" = Linux ]
}

# The gigabytes free on the PC under WSL; nothing on any other host, or when Windows does not say.
windows_free_gb() {
  local powershell=/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
  grep -qi microsoft /proc/version 2>/dev/null && [ -x "$powershell" ] || return 0
  "$powershell" -NoProfile -Command \
    '[int]((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB)' </dev/null 2>/dev/null | tr -dc '0-9' || true
}

# The gigabytes a Linux build may take. WSL's own count is of its cap, not of the PC's memory:
# with a Windows build running it is no more than what Windows has free, less 4 kept for it
# (or the second argument), and the page cache the VM already holds. The first argument is
# /proc/meminfo, or a test's copy.
linux_memory_gb() {
  local avail cache windows
  read -r avail cache <<<"$(awk '/^MemAvailable:/ { a = $2 } /^MemFree:/ { f = $2 }
    END { c = a - f; printf "%d %d", a / 1048576, (c > 0 ? c : 0) / 1048576 }' "${1:-/proc/meminfo}")"
  windows="$(windows_free_gb)"
  if [ -n "$windows" ]; then
    windows=$((windows - ${2:-4} + cache))
    [ "$windows" -ge 0 ] || windows=0
    [ "$windows" -ge "$avail" ] || avail="$windows"
  fi
  echo "$avail"
}

# How many jobs this many gigabytes carry on this many processors: one each, and no fewer than 4.
linux_jobs() {
  local jobs="$1"
  [ "$jobs" -le "$2" ] || jobs="$2"
  [ "$jobs" -ge 4 ] || jobs=4
  echo "$jobs"
}

# The gigabytes the processes of the build in this output folder hold, which stopping it gives
# back. siso and all it starts run in that folder; another build's do not.
linux_build_gb() {
  local pid rss name sum=0
  while read -r pid rss name; do
    case "$name" in clang|clang++|ld.lld|lld|siso) ;; *) continue ;; esac
    if [ "/proc/$pid/cwd" -ef "$1" ]; then sum=$((sum + rss)); fi
  done < <(ps -eo pid=,rss=,comm=)
  echo $((sum / 1048576))
}

# What a minute of a running Linux build says about its job count, with the count that fits, as
# tooling/win/build.ps1's Get-JobPressure does: "low N" when memory has all but run out, "high N"
# when there is room for half as many jobs again (and four more), nothing otherwise. A build with
# few compilers left has only its links to do: neither more jobs nor fewer would help it, and a
# stop loses the links. The arguments: the jobs, the compilers running, the most jobs there may
# be, linux_build_gb, and /proc/meminfo or a test's copy.
linux_job_pressure() {
  local jobs="$1" compilers="$2" most="$3" own="$4" meminfo="${5:-/proc/meminfo}" fits
  fits="$(linux_jobs "$(($(linux_memory_gb "$meminfo") + own))" "$most")"
  if [ "$jobs" -gt 4 ] && [ $((2 * compilers)) -gt "$jobs" ] &&
    [ "$(linux_memory_gb "$meminfo" 0)" -lt 2 ]; then
    [ "$fits" -le $((jobs / 2)) ] || fits=$((jobs / 2))
    [ "$fits" -ge 4 ] || fits=4
    echo "low $fits"
  elif [ $((4 * compilers)) -ge $((3 * jobs)) ] && [ $((2 * fits)) -ge $((3 * jobs)) ] &&
    [ $((fits - jobs)) -ge 4 ]; then
    echo "high $fits"
  fi
}

# The hosts whose checkout is shallow, with no git cache: one commit of the pinned tag,
# fetched by name, and dependencies synced with --no-history. Windows has always been
# made this way, and the Linux build is made the same way.
shallow_checkout_host() {
  is_windows || is_linux
}

# macOS arm64, the release machine; Git for Windows on x86_64, the Windows port; or
# Linux on x86_64, the trial Linux build.
require_supported_host() {
  if is_windows; then
    [ "$(uname -m)" = "x86_64" ] || die "the Windows port builds on x86_64 only (got $(uname -m))"
    return 0
  fi
  if is_linux; then
    [ "$(uname -m)" = "x86_64" ] || die "the Linux build is x86_64 only (got $(uname -m))"
    return 0
  fi
  require_macos_arm64
}

# What gclient and the build need on Windows, as tooling/win/build.ps1 sets them for
# a build: the installed Visual Studio and never Google's packaged toolchain, and a
# short directory for vpython's venv, since a long %LOCALAPPDATA% blows past MAX_PATH
# (docs/HANDOFF.md, trap 34). STEDDING_VPYTHON_ROOT is a Windows path, as it is there.
windows_build_env() {
  export DEPOT_TOOLS_WIN_TOOLCHAIN=0
  if [ -n "${STEDDING_VPYTHON_ROOT:-}" ]; then
    export VPYTHON_ROOT="$STEDDING_VPYTHON_ROOT"
  fi
  [ -n "${VPYTHON_ROOT:-}" ] ||
    warn "VPYTHON_ROOT is not set: vpython's venv may pass MAX_PATH (trap 34); set STEDDING_VPYTHON_ROOT to a short directory"
  return 0
}

# --------------------------------------------------------------------------
# Launching the built browser from a tool (tooling/capture-state, tooling/drive).
#
# A tool must never touch the Stedding someone is using. So it refuses to start
# while any other process with the app's bundle id runs, it launches the build
# through LaunchServices in the background (open -g) instead of executing the
# binary, it watches that the browser never becomes the frontmost app, and it
# stops only the pid it launched. Everything here is stock macOS: plutil,
# lsappinfo, open and ps. No PyObjC is needed except for the polite quit, and
# without it the stop falls back to SIGKILL.

# A path made absolute against the current directory. An app launched through
# LaunchServices starts in /, so a relative profile or log path would land there.
absolute_path() {
  case "$1" in
    /*) printf '%s' "$1" ;;
    *) printf '%s/%s' "$(pwd)" "$1" ;;
  esac
}

# The CFBundleIdentifier of an app bundle.
app_bundle_id() {
  plutil -extract CFBundleIdentifier raw -o - "$1/Contents/Info.plist" 2>/dev/null
}

# The bundle's main executable, with symlinks in the path resolved, since that is
# the path ps reports for the running process.
app_executable() {
  local name dir
  name="$(plutil -extract CFBundleExecutable raw -o - "$1/Contents/Info.plist" 2>/dev/null)" || return 1
  [ -n "$name" ] || return 1
  dir="$(cd "$1" 2>/dev/null && pwd -P)" || return 1
  printf '%s/Contents/MacOS/%s' "$dir" "$name"
}

# Pids of processes whose executable is exactly $1, one per line.
pids_running_executable() {
  ps -axww -o pid=,comm= 2>/dev/null |
    awk -v exe="$1" '{ pid = $1; sub(/^[ \t]*[0-9]+[ \t]+/, ""); if ($0 == exe) print pid }' || true
}

# Pids of every running instance of an app: what LaunchServices lists under its
# bundle id (an installed copy, a build a crashed run left behind), plus anything
# running this bundle's own executable. One per line, sorted.
app_instance_pids() {
  local app="$1" id exe asn
  id="$(app_bundle_id "$app")" || return 1
  exe="$(app_executable "$app")" || return 1
  {
    lsappinfo find bundleid="$id" 2>/dev/null | while IFS= read -r asn; do
      [ -n "$asn" ] || continue
      lsappinfo_pid "$asn"
    done || true
    pids_running_executable "$exe"
  } | sort -un
}

# Refuses to go on while another instance of the app runs. An installed
# Stedding in use shares the bundle id with every build, and a tool that starts beside
# it could photograph it or type into it (docs/history/plan-2026-09-26.md PLT-3).
require_no_other_instance() {
  local app="$1" id pids
  id="$(app_bundle_id "$app")" || die "no CFBundleIdentifier in $app/Contents/Info.plist"
  pids="$(app_instance_pids "$app" | paste -sd' ' -)"
  [ -z "$pids" ] || die "another app with bundle id $id is running (pid $pids): yours, or one a
     crashed run left behind. This tool refuses to run beside it, so it can never
     capture or type into the wrong browser. Quit that one first."
}

# The real pointer's position in global display points, origin at the main
# display's top left, as "x y". Reading it is not input.
pointer_position() {
  python3 -c 'import Quartz; p = Quartz.CGEventGetLocation(Quartz.CGEventCreate(None)); print(int(p.x), int(p.y))'
}

# Whether the pointer rests where a window opened at the main display's top left
# (--window-position=0,0) with the size "W,H" can lie. The margins take in the
# menu bar the window opens under and a few points of shadow.
pointer_over_window() {
  local size="$1" w h x y
  w="${size%%,*}"
  h="${size##*,}"
  read -r x y <<<"$(pointer_position)" || return 1
  [ "$x" -ge 0 ] && [ "$y" -ge 0 ] && [ "$x" -lt $((w + 16)) ] && [ "$y" -lt $((h + 80)) ]
}

# Keeps the pointer off a window about to open there (docs/HANDOFF.md, trap 136):
# a window that opens under a resting pointer hovers what lies under it, and a
# capture keeps that hover. Parks the pointer with tooling/park-cursor, which moves
# it only after ten seconds with no mouse or keyboard input, so it never takes the
# pointer from someone using the machine; while they work it waits up to a minute
# for them to move it or stop. Returns 1 when the pointer is still there.
keep_pointer_off_window() {
  local size="$1" waited=0
  pointer_over_window "$size" || return 0
  while [ "$waited" -le 60 ]; do
    if "$STEDDING_ROOT/tooling/park-cursor" >/dev/null 2>&1; then
      if pointer_over_window "$size"; then
        return 1
      fi
      return 0
    fi
    sleep 5
    waited=$((waited + 5))
    pointer_over_window "$size" || return 0
  done
  return 1
}

# The window captures, the drive and the polite quit talk to the window server
# through PyObjC. Checked before a launch, so a missing module does not leave a
# browser starting for nothing.
require_pyobjc() {
  python3 -c 'import Quartz, AppKit' 2>/dev/null ||
    die "$(command -v python3 || echo python3) cannot import Quartz and AppKit (PyObjC); install pyobjc for it, or put a python3 that has it first on PATH"
}

# The pid lsappinfo names for app $1 (an ASN), or nothing. It prints '"pid"=123'
# before macOS 27 and '    pid = 123 ...' on it; reading only the first form, the
# focus guards saw no app in front at all on macOS 27.
lsappinfo_pid() {
  lsappinfo info -only pid "$1" 2>/dev/null |
    sed -n 's/^[[:space:]]*"\{0,1\}pid"\{0,1\}[[:space:]]*=[[:space:]]*\([0-9][0-9]*\).*$/\1/p' || true
}

# The pid of the frontmost app, or nothing when LaunchServices does not say.
frontmost_pid() {
  local asn
  asn="$(lsappinfo front 2>/dev/null || true)"
  [ -n "$asn" ] || return 0
  lsappinfo_pid "$asn"
}

# Starts an app bundle as a new instance through LaunchServices without bringing
# it forward (open -g -n), stdout discarded and stderr in $2, and sets
# LAUNCHED_PID. The pid is the one process running this bundle's executable,
# which is unambiguous because callers refuse to start beside another instance.
# LAUNCHING_EXE stays set until the pid is known, so an interrupted launch can
# still be stopped (stop_launched_app).
LAUNCHED_PID=""
LAUNCHING_EXE=""
launch_in_background() {
  local app="$1" log="$2" exe pid="" _
  shift 2
  exe="$(app_executable "$app")" || die "no executable in $app"
  # open appends to the file; a log is this run's alone, or an earlier run's
  # abort would fail this one.
  : > "$log" || die "cannot write the log $log"
  LAUNCHED_PID=""
  LAUNCHING_EXE="$exe"
  # STEDDING_LAUNCH_ENV: "NAME=value NAME=value" for the launched process alone, such
  # as a scratch HOME whose Arc sidebar the welcome flow reads (tooling/readme).
  local env_args=() pair
  for pair in ${STEDDING_LAUNCH_ENV:-}; do
    env_args+=(--env "$pair")
  done
  open -g -n -a "$app" --stdout /dev/null --stderr "$log" ${env_args[@]+"${env_args[@]}"} \
    --args "$@" || die "open could not launch $app"
  for _ in $(seq 1 40); do
    pid="$(pids_running_executable "$exe")"
    [ -n "$pid" ] && break
    sleep 0.25
  done
  case "$pid" in
    '') die "launched $app, but no process runs $exe after 10 s; see $log" ;;
    *[!0-9]*)
      # Another run started the same build at the same moment. Stopping either
      # could stop someone else's, so neither is touched.
      LAUNCHING_EXE=""
      die "more than one process runs $exe ($(printf '%s' "$pid" | paste -sd' ' -)); not guessing which one is ours, and not stopping either" ;;
  esac
  LAUNCHED_PID="$pid"
  LAUNCHING_EXE=""
}

# Waits $2 seconds (a fraction is fine) while pid $1 runs, watching the
# frontmost app, and returns 1 if that pid was ever it: from that moment the keys
# of whoever is at the machine went to it. With $3 = stop, returns 1 at that
# moment instead of finishing the wait. Stops waiting early if the pid exits.
wait_unfocused() {
  local pid="$1" seconds="$2" mode="${3:-}" ticks i=0 took=0
  case "$seconds" in
    ''|*[!0-9.]*|*.*.*) die "a wait needs a number of seconds, got '$seconds'" ;;
  esac
  ticks="$(awk -v s="$seconds" 'BEGIN { t = int(s * 4 + 0.5); print (t < 1 ? 1 : t) }')"
  while [ "$i" -lt "$ticks" ]; do
    if [ "$(frontmost_pid)" = "$pid" ]; then
      took=1
      [ "$mode" != stop ] || return 1
    fi
    kill -0 "$pid" 2>/dev/null || break
    sleep 0.25
    i=$((i + 1))
  done
  [ "$(frontmost_pid)" != "$pid" ] || took=1
  [ "$took" -eq 0 ]
}

# Quits one app by pid: the AppleEvent first, which flushes Chromium's session
# files (docs/HANDOFF.md, trap 4), then SIGKILL if it is still up after $2 half
# seconds (default 20). Never by name or bundle id, so another Stedding on the
# Mac is untouched.
stop_app_pid() {
  local pid="$1" tries="${2:-20}" _
  kill -0 "$pid" 2>/dev/null || return 0
  if ! python3 "$STEDDING_ROOT/tooling/window_by_pid.py" --quit "$pid"; then
    warn "could not ask pid $pid to quit"
  fi
  for _ in $(seq 1 "$tries"); do
    kill -0 "$pid" 2>/dev/null || return 0
    sleep 0.5
  done
  warn "pid $pid did not quit; killing it (session files may be stale)"
  kill -9 "$pid" 2>/dev/null || true
}

# Stops what launch_in_background started, including a launch interrupted before
# its pid was known: then the one process running the build's executable is
# ours, since the launch was refused if any ran before it. Safe to call twice;
# for EXIT traps.
stop_launched_app() {
  local tries="${1:-20}" pid
  if [ -n "$LAUNCHED_PID" ]; then
    stop_app_pid "$LAUNCHED_PID" "$tries"
  elif [ -n "$LAUNCHING_EXE" ]; then
    pid="$(pids_running_executable "$LAUNCHING_EXE")"
    case "$pid" in
      '') ;;
      *[!0-9]*) warn "more than one process runs $LAUNCHING_EXE ($(printf '%s' "$pid" | paste -sd' ' -)); stopping none" ;;
      *) stop_app_pid "$pid" "$tries" ;;
    esac
  fi
  LAUNCHED_PID=""
  LAUNCHING_EXE=""
}
