#!/usr/bin/env python3
"""Performance measurement harness for the budgets in docs/ROADMAP.md#the-quality-bar,
and for the before-and-after each release gets against the one before it (S-331).

The budgets are expressed as *overhead relative to vanilla Chromium at the same
pinned version, same build configuration, same hardware*. So this harness is built to
measure two builds the same way and subtract, not to produce impressive absolute
numbers. Absolute numbers are reported because they are needed to check the two
absolute budgets, and are otherwise not promises. `compare` does the subtraction.

What is measured, precisely:

  startup-cold   Time from process launch to the first animation frame painted by a
                 trivial local page, with a brand new profile directory. This is the
                 operational reading of "launch to first accepted input": the browser
                 cannot accept input into a page it has not painted.

  startup-warm   The same measurement against a profile that has already been used and
                 is restoring the ten-site list.

  memory         The private memory summed across the launched browser process and
                 all of its descendants, after loading the ten-site list and idling,
                 per the quality bar (docs/ROADMAP.md). Not RSS, which counts a shared
                 page once per process. Per platform, the figure the system's own
                 monitor shows: phys_footprint on macOS (Activity Monitor), private
                 bytes, the commit charge, on Windows (what Chromium's own memory
                 metrics call the private footprint there), anonymous resident memory
                 plus swap on Linux.

  idle CPU       The CPU time the same processes use during that idle minute, as a
                 percentage of one core.

Sidebar tab switching and the command bar ship, but are not measured here yet: they
are deliberately absent rather than stubbed (docs/ROADMAP.md#the-quality-bar, budgets TBD).

Usage:
    tooling/measure/harness.py all       --app <app> --out results.json
    tooling/measure/harness.py startup   --app <app> --mode cold --runs 10
    tooling/measure/harness.py memory    --app <app> --runs 5
    tooling/measure/harness.py compare   before.json after.json [--threshold 10]

<app> is a .app bundle on macOS; on Windows the folder holding chrome.exe (a copy of an
installed Application folder, or an output folder) or chrome.exe itself; on Linux the
folder holding the browser (stedding or chrome) or the binary.
STEDDING_MEASURE_LOAD_S and STEDDING_MEASURE_IDLE_S shorten the load and idle waits for a
trial run; the results record them, and `compare` refuses two runs that differ in them.
"""

from __future__ import annotations

import argparse
import ctypes
import json
import os
import platform
import plistlib
import queue
import re
import shutil
import statistics
import subprocess
import sys
import tempfile
import threading
import time
from contextlib import contextmanager
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

HERE = Path(__file__).resolve().parent
SITES_FILE = HERE / "sites.txt"
LOCAL_SITES_FILE = HERE / "sites-local.txt"
LOCAL_SITES_DIR = HERE / "local-sites"
# Which list read_sites() serves: "live" (sites.txt) or "local" (sites-local.txt,
# ten pages under local-sites/ opened as file:// URLs). Set from --sites.
SITE_LIST = "live"
SYSTEM = platform.system()

# Time budget for a single run before it is declared failed rather than slow.
RUN_TIMEOUT_S = 90
# The quality bar (docs/ROADMAP.md): "after loading a fixed 10-site list and idling 60 s".
IDLE_SECONDS = float(os.environ.get("STEDDING_MEASURE_IDLE_S") or 60)
# Time allowed for the ten tabs to finish loading before the idle period starts.
LOAD_SECONDS = float(os.environ.get("STEDDING_MEASURE_LOAD_S") or 30)
# compare: a change larger than this, in percent, is reported as a regression. The
# quality bar's budgets are "within 10%" of vanilla.
DEFAULT_THRESHOLD = 10.0


# --------------------------------------------------------------------- local server

PAINT_PAGE = b"""<!doctype html>
<meta charset="utf-8">
<title>startup probe</title>
<style>html,body{margin:0;height:100%;background:#111}</style>
<body>
<script>
// Report the first frame the compositor actually presents. rAF fires before paint,
// so the report is deferred one further frame to land after it.
requestAnimationFrame(function () {
  requestAnimationFrame(function () {
    navigator.sendBeacon('/painted', '1');
  });
});
</script>
"""


class ProbeHandler(BaseHTTPRequestHandler):
    """Records the moment the browser reports its first painted frame."""

    def do_GET(self):  # noqa: N802 - required by BaseHTTPRequestHandler
        if self.path == "/start":
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(PAINT_PAGE)))
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(PAINT_PAGE)
        else:
            self.send_response(404)
            self.end_headers()

    def do_POST(self):  # noqa: N802
        if self.path == "/painted":
            self.server.painted.put(time.perf_counter())  # type: ignore[attr-defined]
        length = int(self.headers.get("Content-Length") or 0)
        if length:
            self.rfile.read(length)
        self.send_response(204)
        self.end_headers()

    def log_message(self, *_args):
        pass  # Silence the default stderr access log.


def start_probe_server() -> tuple[HTTPServer, int]:
    server = HTTPServer(("127.0.0.1", 0), ProbeHandler)
    server.painted = queue.Queue()  # type: ignore[attr-defined]
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return server, server.server_address[1]


# ------------------------------------------------------------------------ the browser

def app_executable(app: Path) -> Path:
    """The browser binary: inside a macOS .app bundle, or chrome.exe (Windows) or the
    browser (Linux) in a folder, or the binary itself."""
    if SYSTEM == "Darwin":
        info = app / "Contents" / "Info.plist"
        if not info.is_file():
            raise SystemExit(f"{app} does not look like an .app bundle (no Info.plist)")
        with info.open("rb") as fh:
            name = plistlib.load(fh)["CFBundleExecutable"]
        exe = app / "Contents" / "MacOS" / name
        if not exe.is_file():
            raise SystemExit(f"executable {exe} not found")
        return exe
    if app.is_file():
        return app
    names = ["chrome.exe"] if SYSTEM == "Windows" else ["stedding", "chrome"]
    for name in names:
        if (app / name).is_file():
            return app / name
    raise SystemExit(f"no {' or '.join(names)} in {app}")


def app_version(app: Path) -> str:
    if SYSTEM == "Darwin":
        with (app / "Contents" / "Info.plist").open("rb") as fh:
            data = plistlib.load(fh)
        return str(data.get("CFBundleShortVersionString") or data.get("CFBundleVersion") or "unknown")
    exe = app_executable(app)
    if SYSTEM == "Windows":
        return _windows_file_version(exe) or "unknown"
    try:
        out = subprocess.run([str(exe), "--version"], capture_output=True, text=True,
                             timeout=30).stdout
    except (OSError, subprocess.TimeoutExpired):
        return "unknown"
    found = re.findall(r"\d+(?:\.\d+){2,3}", out)
    return found[-1] if found else "unknown"


def base_flags(profile: Path) -> list[str]:
    """Flags shared by every run.

    Kept to the minimum that makes a measurement reproducible. Nothing here changes
    what is being measured: no feature toggles, no renderer tuning, no benchmarking
    mode. A flag that would make the browser faster than a user's browser has no
    business in a baseline.
    """
    flags = [
        f"--user-data-dir={profile}",
        "--no-first-run",
        "--no-default-browser-check",
        # Suppress the "restore pages?" bubble, which otherwise steals focus and
        # differs between cold and warm runs for reasons unrelated to startup cost.
        "--disable-session-crashed-bubble",
    ]
    if SYSTEM == "Darwin":
        # A throwaway profile has no secrets; the real keychain would prompt
        # during an unattended run.
        flags.insert(1, "--use-mock-keychain")
    return flags


@contextmanager
def scratch_profile(prefix: str):
    """A throwaway profile folder. Removed once the browser's processes are gone; on
    Windows a file a closing process still holds would stop a plain removal."""
    path = Path(tempfile.mkdtemp(prefix=prefix))
    try:
        yield path
    finally:
        for _ in range(10):
            shutil.rmtree(path, ignore_errors=True)
            if not path.exists():
                break
            time.sleep(1)


def stop(proc: subprocess.Popen, timeout: float = 20.0) -> None:
    """Ends the browser and waits for every process it started to go: a profile is
    reused, or removed, only when nothing holds it."""
    tree = process_tree(proc.pid) if proc.poll() is None else []
    proc.terminate()
    try:
        proc.wait(timeout=timeout)
    except subprocess.TimeoutExpired:
        proc.kill()
        proc.wait(timeout=10)
    deadline = time.monotonic() + timeout
    left = [pid for pid in tree if pid != proc.pid]
    while left and time.monotonic() < deadline:
        left = [pid for pid in left if process_alive(pid)]
        if left:
            time.sleep(0.25)
    for pid in left:
        kill_process(pid)


# ------------------------------------------------------------ processes, per platform
#
# Memory: macOS reports several different "memory used" numbers and they disagree by a
# factor of three. Summing `ps` RSS across a browser's processes counts every shared page
# once per process: measured here at 9599 MB for a three-tab session whose real cost was
# 3104 MB. phys_footprint is the metric Activity Monitor shows and the one Apple treats
# as a process's memory cost; it is read here through proc_pid_rusage, which agrees with
# `vmmap --summary` exactly while costing 0.4 ms per process instead of roughly a second.
# Windows' counterpart is a process's private bytes (its commit charge), Linux's its
# anonymous resident memory plus its swap: each what Chromium's own memory metrics call
# the private footprint on that system.

MEMORY_METRIC = {"Darwin": "phys_footprint", "Windows": "private_bytes",
                 "Linux": "rss_anon_plus_swap"}.get(SYSTEM, "unknown")

if SYSTEM == "Darwin":
    _libc = ctypes.CDLL("/usr/lib/libSystem.B.dylib", use_errno=True)
    _RUSAGE_INFO_V2 = 2
    # rusage_info_v2: a 16-byte uuid, ri_user_time, ri_system_time and five more uint64
    # fields, then ri_phys_footprint. The two times are in Mach absolute time units.
    _USER_TIME_OFFSET = 16
    _PHYS_FOOTPRINT_OFFSET = 16 + 7 * 8

    class _Timebase(ctypes.Structure):
        _fields_ = [("numer", ctypes.c_uint32), ("denom", ctypes.c_uint32)]

    _timebase = _Timebase()
    _libc.mach_timebase_info(ctypes.byref(_timebase))
    _MACH_TO_S = _timebase.numer / _timebase.denom / 1e9

    def _rusage(pid: int) -> bytes | None:
        buf = ctypes.create_string_buffer(512)
        rc = _libc.proc_pid_rusage(ctypes.c_int(pid), ctypes.c_int(_RUSAGE_INFO_V2),
                                   ctypes.byref(buf))
        return None if rc != 0 else buf.raw

    def process_memory(pid: int) -> int | None:
        raw = _rusage(pid)
        if raw is None:
            return None
        off = _PHYS_FOOTPRINT_OFFSET
        return int.from_bytes(raw[off:off + 8], sys.byteorder)

    def process_cpu(pid: int) -> tuple[float, float] | None:
        """(seconds of CPU so far, an identity for the process: 0, ps gives live pids)."""
        raw = _rusage(pid)
        if raw is None:
            return None
        off = _USER_TIME_OFFSET
        user = int.from_bytes(raw[off:off + 8], sys.byteorder)
        system = int.from_bytes(raw[off + 8:off + 16], sys.byteorder)
        return (user + system) * _MACH_TO_S, 0.0

elif SYSTEM == "Windows":
    from ctypes import wintypes

    _k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    _TH32CS_SNAPPROCESS = 0x2
    _PROCESS_QUERY_LIMITED_INFORMATION = 0x1000
    _PROCESS_VM_READ = 0x10
    _PROCESS_TERMINATE = 0x1
    _STILL_ACTIVE = 259
    _INVALID_HANDLE = ctypes.c_void_p(-1).value

    class _ProcessEntry(ctypes.Structure):
        _fields_ = [("dwSize", wintypes.DWORD), ("cntUsage", wintypes.DWORD),
                    ("th32ProcessID", wintypes.DWORD), ("th32DefaultHeapID", ctypes.c_size_t),
                    ("th32ModuleID", wintypes.DWORD), ("cntThreads", wintypes.DWORD),
                    ("th32ParentProcessID", wintypes.DWORD), ("pcPriClassBase", ctypes.c_long),
                    ("dwFlags", wintypes.DWORD), ("szExeFile", wintypes.WCHAR * 260)]

    class _MemoryCounters(ctypes.Structure):
        _fields_ = [("cb", wintypes.DWORD), ("PageFaultCount", wintypes.DWORD),
                    ("PeakWorkingSetSize", ctypes.c_size_t), ("WorkingSetSize", ctypes.c_size_t),
                    ("QuotaPeakPagedPoolUsage", ctypes.c_size_t),
                    ("QuotaPagedPoolUsage", ctypes.c_size_t),
                    ("QuotaPeakNonPagedPoolUsage", ctypes.c_size_t),
                    ("QuotaNonPagedPoolUsage", ctypes.c_size_t),
                    ("PagefileUsage", ctypes.c_size_t), ("PeakPagefileUsage", ctypes.c_size_t),
                    ("PrivateUsage", ctypes.c_size_t)]

    _k32.CreateToolhelp32Snapshot.restype = wintypes.HANDLE
    _k32.CreateToolhelp32Snapshot.argtypes = [wintypes.DWORD, wintypes.DWORD]
    _k32.Process32FirstW.argtypes = [wintypes.HANDLE, ctypes.POINTER(_ProcessEntry)]
    _k32.Process32NextW.argtypes = [wintypes.HANDLE, ctypes.POINTER(_ProcessEntry)]
    _k32.OpenProcess.restype = wintypes.HANDLE
    _k32.OpenProcess.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
    _k32.CloseHandle.argtypes = [wintypes.HANDLE]
    _k32.GetProcessTimes.argtypes = [wintypes.HANDLE] + [ctypes.POINTER(wintypes.FILETIME)] * 4
    _k32.GetExitCodeProcess.argtypes = [wintypes.HANDLE, ctypes.POINTER(wintypes.DWORD)]
    _k32.TerminateProcess.argtypes = [wintypes.HANDLE, wintypes.UINT]
    _k32.K32GetProcessMemoryInfo.argtypes = [wintypes.HANDLE, ctypes.POINTER(_MemoryCounters),
                                             wintypes.DWORD]

    def _open(pid: int, access: int):
        handle = _k32.OpenProcess(access, False, pid)
        return handle or None

    def _filetime(ft) -> int:
        return (ft.dwHighDateTime << 32) | ft.dwLowDateTime

    def _times(pid: int) -> tuple[int, int] | None:
        """(creation time, kernel + user time), both in 100 ns units."""
        handle = _open(pid, _PROCESS_QUERY_LIMITED_INFORMATION)
        if handle is None:
            return None
        try:
            created, exited, kernel, user = (wintypes.FILETIME() for _ in range(4))
            if not _k32.GetProcessTimes(handle, ctypes.byref(created), ctypes.byref(exited),
                                        ctypes.byref(kernel), ctypes.byref(user)):
                return None
            return _filetime(created), _filetime(kernel) + _filetime(user)
        finally:
            _k32.CloseHandle(handle)

    def _parents() -> dict[int, int]:
        snapshot = _k32.CreateToolhelp32Snapshot(_TH32CS_SNAPPROCESS, 0)
        if snapshot in (None, _INVALID_HANDLE):
            raise SystemExit("CreateToolhelp32Snapshot failed")
        parents: dict[int, int] = {}
        try:
            entry = _ProcessEntry()
            entry.dwSize = ctypes.sizeof(_ProcessEntry)
            ok = _k32.Process32FirstW(snapshot, ctypes.byref(entry))
            while ok:
                parents[int(entry.th32ProcessID)] = int(entry.th32ParentProcessID)
                ok = _k32.Process32NextW(snapshot, ctypes.byref(entry))
        finally:
            _k32.CloseHandle(snapshot)
        return parents

    def process_memory(pid: int) -> int | None:
        handle = (_open(pid, _PROCESS_QUERY_LIMITED_INFORMATION | _PROCESS_VM_READ)
                  or _open(pid, _PROCESS_QUERY_LIMITED_INFORMATION))
        if handle is None:
            return None
        try:
            counters = _MemoryCounters()
            counters.cb = ctypes.sizeof(_MemoryCounters)
            if not _k32.K32GetProcessMemoryInfo(handle, ctypes.byref(counters), counters.cb):
                return None
            return int(counters.PrivateUsage)
        finally:
            _k32.CloseHandle(handle)

    def process_cpu(pid: int) -> tuple[float, float] | None:
        times = _times(pid)
        if times is None:
            return None
        created, cpu = times
        return cpu / 1e7, float(created)

    def process_alive(pid: int) -> bool:
        handle = _open(pid, _PROCESS_QUERY_LIMITED_INFORMATION)
        if handle is None:
            return False
        try:
            code = wintypes.DWORD()
            return bool(_k32.GetExitCodeProcess(handle, ctypes.byref(code))) and \
                code.value == _STILL_ACTIVE
        finally:
            _k32.CloseHandle(handle)

    def kill_process(pid: int) -> None:
        handle = _open(pid, _PROCESS_TERMINATE)
        if handle is not None:
            _k32.TerminateProcess(handle, 1)
            _k32.CloseHandle(handle)

    def process_tree(root_pid: int) -> list[int]:
        """The launched process and every descendant of it. Windows reuses a dead
        process's id, and keeps a parent's id in a child whose parent has exited, so a
        child counts only when it was made after its parent."""
        parents = _parents()
        created = {}
        children: dict[int, list[int]] = {}
        for pid, ppid in parents.items():
            children.setdefault(ppid, []).append(pid)
        seen: list[int] = []
        stack = [root_pid]
        while stack:
            pid = stack.pop()
            if pid in seen:
                continue
            seen.append(pid)
            for child in children.get(pid, []):
                if child == pid:
                    continue
                for p in (pid, child):
                    if p not in created:
                        times = _times(p)
                        created[p] = times[0] if times else None
                if created[child] is not None and created[pid] is not None \
                        and created[child] >= created[pid]:
                    stack.append(child)
        return seen

elif SYSTEM == "Linux":
    _CLOCK_TICKS = os.sysconf("SC_CLK_TCK")

    def _stat_fields(pid: int) -> list[str] | None:
        try:
            text = Path(f"/proc/{pid}/stat").read_text()
        except OSError:
            return None
        # The command name is in parentheses and may hold spaces; fields follow it.
        return text[text.rfind(")") + 2:].split()

    def process_memory(pid: int) -> int | None:
        try:
            status = Path(f"/proc/{pid}/status").read_text()
        except OSError:
            return None
        kb = 0
        for key in ("RssAnon", "VmSwap"):
            m = re.search(rf"^{key}:\s+(\d+) kB", status, re.M)
            if m:
                kb += int(m.group(1))
        return kb * 1024

    def process_cpu(pid: int) -> tuple[float, float] | None:
        fields = _stat_fields(pid)
        if fields is None:
            return None
        # After the name: state is field 3, so utime (14) and stime (15) are at 11 and
        # 12, starttime (22) at 19.
        return (int(fields[11]) + int(fields[12])) / _CLOCK_TICKS, float(fields[19])

if SYSTEM in ("Darwin", "Linux"):
    def process_alive(pid: int) -> bool:
        try:
            os.kill(pid, 0)
        except ProcessLookupError:
            return False
        except PermissionError:
            return True
        return True

    def kill_process(pid: int) -> None:
        try:
            os.kill(pid, 9)
        except OSError:
            pass

    def process_tree(root_pid: int) -> list[int]:
        """The launched process and every descendant of it.

        Deliberately not "every process whose executable lives in this app bundle": on a
        machine where anything else is driving a copy of the same browser — a test runner,
        another agent, a second measurement — that matches their processes too. Observed
        while validating this harness: 93 processes matched by bundle path where the tree
        held 69.
        """
        out = subprocess.run(["ps", "-Ao", "pid=,ppid="],
                             capture_output=True, text=True, check=True).stdout
        children: dict[int, list[int]] = {}
        for line in out.splitlines():
            parts = line.split()
            if len(parts) == 2:
                try:
                    children.setdefault(int(parts[1]), []).append(int(parts[0]))
                except ValueError:
                    continue
        seen: list[int] = []
        stack = [root_pid]
        while stack:
            pid = stack.pop()
            if pid in seen:
                continue
            seen.append(pid)
            stack.extend(children.get(pid, []))
        return seen


def tree_memory_bytes(root_pid: int) -> tuple[int, int, int]:
    """(total bytes, processes counted, processes in the tree)."""
    total = 0
    counted = 0
    tree = process_tree(root_pid)
    for pid in tree:
        value = process_memory(pid)
        if value is not None:
            total += value
            counted += 1
    return total, counted, len(tree)


def tree_cpu(root_pid: int) -> dict[int, tuple[float, float]]:
    """Each process of the tree: (CPU seconds so far, its identity)."""
    result = {}
    for pid in process_tree(root_pid):
        value = process_cpu(pid)
        if value is not None:
            result[pid] = value
    return result


def cpu_between(before: dict[int, tuple[float, float]],
                after: dict[int, tuple[float, float]]) -> float:
    """CPU seconds the tree used between two readings. A process born in between counts
    whole; one that ended in between is not seen at the second reading and is missed."""
    used = 0.0
    for pid, (cpu, identity) in after.items():
        earlier = before.get(pid)
        if earlier is not None and earlier[1] == identity and cpu >= earlier[0]:
            used += cpu - earlier[0]
        else:
            used += cpu
    return used


def read_sites() -> list[str]:
    source = LOCAL_SITES_FILE if SITE_LIST == "local" else SITES_FILE
    sites = [
        line.strip()
        for line in source.read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.startswith("#")
    ]
    if len(sites) != 10:
        raise SystemExit(f"{source} must contain exactly 10 sites, found {len(sites)}")
    if SITE_LIST == "local":
        # The same bytes every run, no network, no third-party frames: the
        # list for comparing two builds rather than for absolute numbers.
        sites = [(LOCAL_SITES_DIR / name).resolve().as_uri() for name in sites]
    return sites


# ----------------------------------------------------------------------- startup

def measure_startup_once(app: Path, profile: Path, extra_urls: list[str],
                         extra_flags: list[str] | None = None) -> float | None:
    """One launch. Returns seconds from exec to first painted frame, or None."""
    server, port = start_probe_server()
    try:
        probe_url = f"http://127.0.0.1:{port}/start"
        argv = [str(app_executable(app)), *base_flags(profile),
                *(extra_flags or []), *extra_urls, probe_url]

        # Drain anything stale before timing.
        while not server.painted.empty():
            server.painted.get_nowait()

        launched = time.perf_counter()
        proc = subprocess.Popen(argv, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            painted = server.painted.get(timeout=RUN_TIMEOUT_S)
        except queue.Empty:
            return None
        finally:
            stop(proc)
        return painted - launched
    finally:
        server.shutdown()
        server.server_close()


def measure_startup(app: Path, mode: str, runs: int) -> dict:
    """Cold: a new profile per run. Warm: one profile, pre-warmed, reused.

    "Cold" in the quality bar (docs/ROADMAP.md) means a cold *profile*, not a cold machine. The very first
    launch of a binary additionally pays to fault the executable and its frameworks
    into the OS page cache — measured here at roughly three seconds against one on
    subsequent launches. That cost is real but it is paid once per machine, not once
    per browser start, and including it would swamp the overhead we are trying to
    detect. So one launch is performed and discarded before timing begins.
    """
    samples: list[float] = []
    failures = 0

    with scratch_profile("stedding-warmup-") as tmp:
        print("  warmup launch (discarded) ...", file=sys.stderr)
        measure_startup_once(app, tmp, [])
    time.sleep(2)

    if mode == "cold":
        for i in range(runs):
            with scratch_profile("stedding-cold-") as tmp:
                value = measure_startup_once(app, tmp, [])
            _report(i, runs, value)
            if value is None:
                failures += 1
            else:
                samples.append(value)
    else:
        sites = read_sites()
        with scratch_profile("stedding-warm-") as profile:
            # Prime the profile: open the ten sites so the session to be restored
            # actually contains them and the disk cache is populated. This launch is
            # not timed and deliberately carries no probe page — with ten tabs open
            # the probe would land in the background, where requestAnimationFrame
            # does not run, and report a failure that means nothing.
            print("  priming profile with the ten-site list ...", file=sys.stderr)
            prime_argv = [str(app_executable(app)), *base_flags(profile), *sites]
            prime_proc = subprocess.Popen(prime_argv, stdout=subprocess.DEVNULL,
                                          stderr=subprocess.DEVNULL)
            time.sleep(LOAD_SECONDS)
            stop(prime_proc)
            time.sleep(3)
            for i in range(runs):
                # The quality bar specifies "existing profile with 10 restored tabs", so the
                # session must actually be restored. Without this flag the browser
                # opens empty and the measurement is a cold start against a warm cache.
                value = measure_startup_once(app, profile, [],
                                             extra_flags=["--restore-last-session"])
                _report(i, runs, value)
                if value is None:
                    failures += 1
                else:
                    samples.append(value)
                time.sleep(1)

    return _summarise(samples, failures, unit="s")


def _report(i: int, runs: int, value: float | None) -> None:
    shown = f"{value * 1000:8.1f} ms" if value else "   failed"
    print(f"  run {i + 1:>2}/{runs}: {shown}", file=sys.stderr)


# ------------------------------------------------------------- memory and idle CPU

def measure_memory_once(app: Path) -> tuple[int, int, int, float] | None:
    """(bytes, processes counted, processes in the tree, idle CPU %), or None."""
    sites = read_sites()
    with scratch_profile("stedding-mem-") as tmp:
        argv = [str(app_executable(app)), *base_flags(tmp), *sites]
        proc = subprocess.Popen(argv, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            time.sleep(LOAD_SECONDS)   # let ten tabs finish loading
            cpu_before = tree_cpu(proc.pid)
            idle_from = time.perf_counter()
            time.sleep(IDLE_SECONDS)   # then idle, exactly as the quality bar specifies
            cpu_after = tree_cpu(proc.pid)
            idle_cpu = 100.0 * cpu_between(cpu_before, cpu_after) / (time.perf_counter() - idle_from)
            total, counted, found = tree_memory_bytes(proc.pid)
            if counted == 0:
                return None
            return total, counted, found, idle_cpu
        finally:
            stop(proc)
            time.sleep(2)


def measure_memory(app: Path, runs: int) -> tuple[dict, dict]:
    """The memory summary and the idle-CPU summary, from the same runs."""
    samples: list[float] = []
    cpu_samples: list[float] = []
    process_counts: list[int] = []
    failures = 0
    for i in range(runs):
        result = measure_memory_once(app)
        if result is None:
            failures += 1
            print(f"  run {i + 1:>2}/{runs}:    failed", file=sys.stderr)
            continue
        total, counted, found, idle_cpu = result
        mb = total / (1024 * 1024)
        samples.append(mb)
        cpu_samples.append(idle_cpu)
        process_counts.append(counted)
        unread = f" ({found - counted} of {found} unreadable)" if found != counted else ""
        print(f"  run {i + 1:>2}/{runs}: {mb:8.1f} MB across {counted} processes{unread}, "
              f"idle CPU {idle_cpu:.2f}% of a core", file=sys.stderr)
    summary = _summarise(samples, failures, unit="MB")
    summary["metric"] = MEMORY_METRIC
    if process_counts:
        summary["processes_median"] = int(statistics.median(process_counts))
    cpu = _summarise(cpu_samples, failures, unit="% of one core")
    return summary, cpu


# ------------------------------------------------------------------------ reporting

def _summarise(samples: list[float], failures: int, unit: str) -> dict:
    if not samples:
        return {"unit": unit, "runs": 0, "failures": failures, "median": None}
    return {
        "unit": unit,
        "runs": len(samples),
        "failures": failures,
        "median": round(statistics.median(samples), 4),
        "min": round(min(samples), 4),
        "max": round(max(samples), 4),
        "stdev": round(statistics.stdev(samples), 4) if len(samples) > 1 else 0.0,
        "samples": [round(s, 4) for s in samples],
    }


def _int_or_zero(value: str) -> int:
    """sysctl returns "unknown" when it fails; a baseline should not die over that."""
    try:
        return int(value.strip())
    except (ValueError, AttributeError):
        return 0


def _windows_file_version(exe: Path) -> str | None:
    version = ctypes.WinDLL("version")
    size = version.GetFileVersionInfoSizeW(str(exe), None)
    if not size:
        return None
    data = ctypes.create_string_buffer(size)
    if not version.GetFileVersionInfoW(str(exe), 0, size, data):
        return None
    pointer = ctypes.c_void_p()
    length = ctypes.c_uint()
    if not version.VerQueryValueW(data, "\\", ctypes.byref(pointer), ctypes.byref(length)):
        return None
    # VS_FIXEDFILEINFO: signature, struct version, then the file version's two halves.
    words = (ctypes.c_uint32 * 4).from_address(pointer.value)
    ms, ls = words[2], words[3]
    return f"{ms >> 16}.{ms & 0xFFFF}.{ls >> 16}.{ls & 0xFFFF}"


def _machine() -> tuple[str, int, str]:
    """(processor, memory bytes, operating system)."""
    def sh(*cmd: str) -> str:
        try:
            return subprocess.run(cmd, capture_output=True, text=True, check=True).stdout.strip()
        except (subprocess.CalledProcessError, FileNotFoundError):
            return "unknown"

    if SYSTEM == "Darwin":
        return (sh("sysctl", "-n", "machdep.cpu.brand_string"),
                _int_or_zero(sh("sysctl", "-n", "hw.memsize")),
                f"Darwin {sh('sw_vers', '-productVersion')} {platform.machine()}")
    if SYSTEM == "Windows":
        import winreg
        try:
            with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE,
                                r"HARDWARE\DESCRIPTION\System\CentralProcessor\0") as key:
                cpu = str(winreg.QueryValueEx(key, "ProcessorNameString")[0]).strip()
        except OSError:
            cpu = "unknown"
        memory = ctypes.c_ulonglong()
        if not ctypes.windll.kernel32.GetPhysicallyInstalledSystemMemory(ctypes.byref(memory)):
            memory.value = 0
        return cpu, memory.value * 1024, f"Windows {platform.version()} {platform.machine()}"
    cpu = "unknown"
    try:
        m = re.search(r"^model name\s*:\s*(.+)$", Path("/proc/cpuinfo").read_text(), re.M)
        cpu = m.group(1).strip() if m else cpu
        m = re.search(r"^MemTotal:\s+(\d+) kB", Path("/proc/meminfo").read_text(), re.M)
        memory = int(m.group(1)) * 1024 if m else 0
    except OSError:
        memory = 0
    return cpu, memory, f"Linux {platform.release()} {platform.machine()}"


def environment(app: Path) -> dict:
    cpu, memory, system = _machine()
    return {
        # The name only: a full path would carry the machine's user folder into a record
        # committed to docs/perf/.
        "app": app.name,
        "sites": SITE_LIST,
        "app_version": app_version(app),
        "machine": cpu,
        "cpu_count": os.cpu_count(),
        "memory_bytes": memory,
        "os": system,
        "memory_metric": MEMORY_METRIC,
        "load_seconds": LOAD_SECONDS,
        "idle_seconds": IDLE_SECONDS,
        "measured_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
    }


# -------------------------------------------------------------------------- compare

# What must match for two runs to be compared: the same hardware and system, the same
# list, the same metric and the same waits. Absent from an older file means unknown.
COMPARABLE = ("machine", "cpu_count", "memory_bytes", "os", "sites", "memory_metric",
              "load_seconds", "idle_seconds")
LABELS = {
    "startup_cold": "Cold startup to first paint",
    "startup_warm": "Warm startup, ten tabs restored",
    "memory_10_tabs": "Memory, ten tabs after the idle wait",
    "idle_cpu_10_tabs": "Idle CPU, ten tabs",
}


def _shown(value: float | None, unit: str) -> str:
    if value is None:
        return "none"
    if unit == "s":
        return f"{value:.2f} s"
    if unit == "MB":
        return f"{value:.0f} MB"
    return f"{value:.2f}%"


def compare(before_path: Path, after_path: Path, threshold: float) -> int:
    """Prints a Markdown table of the medians, before and after; 1 when a measure is
    slower or larger by more than the threshold, every run after past every run before;
    2 when the two cannot be compared."""
    before = json.loads(before_path.read_text(encoding="utf-8"))
    after = json.loads(after_path.read_text(encoding="utf-8"))
    eb, ea = before.get("environment", {}), after.get("environment", {})
    differ = [key for key in COMPARABLE if eb.get(key) != ea.get(key)]
    if differ:
        for key in differ:
            print(f"not comparable: {key} is {eb.get(key)!r} before and {ea.get(key)!r} after",
                  file=sys.stderr)
        return 2
    print(f"Before: {eb.get('app_version')} ({before_path.name}); "
          f"after: {ea.get('app_version')} ({after_path.name}); {ea.get('os')}, "
          f"{ea.get('machine')}, sites {ea.get('sites')}. "
          f"Medians; a change over {threshold:g}% is marked when every run after is past "
          f"every run before.\n")
    print("| Measure | Before | After | Change |")
    print("|---|---|---|---|")
    worse = untrusted = 0
    for name, label in LABELS.items():
        mb, ma = before.get("measurements", {}).get(name), after.get("measurements", {}).get(name)
        if not mb or not ma:
            continue
        unit = ma.get("unit", "")
        vb, va = mb.get("median"), ma.get("median")
        if vb is None or va is None or mb.get("failures") or ma.get("failures"):
            untrusted += 1
            change = "not trustworthy: failed runs"
        else:
            # Over the threshold counts only when every run after is worse than every run
            # before: the same build measured twice on the PC, 2026-12-10, gave idle CPU
            # 13% apart, the two runs' five samples overlapping.
            apart = ma.get("min", va) > mb.get("max", vb)
            if vb == 0:
                change = "no change" if va == 0 else "from zero"
                over = va > 0
            else:
                pct = 100.0 * (va - vb) / vb
                change = f"{pct:+.1f}%"
                over = pct > threshold
            if over and apart:
                worse += 1
                change += f", over {threshold:g}%"
            elif over:
                change += ", within the runs' spread"
        print(f"| {label} | {_shown(vb, unit)} | {_shown(va, unit)} | {change} |")
    if untrusted:
        return 2
    return 1 if worse else 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("what", choices=["all", "startup", "memory", "compare"])
    parser.add_argument("files", nargs="*", type=Path,
                        help="compare: the earlier and the later results")
    parser.add_argument("--app", type=Path, help="the browser (see above)")
    parser.add_argument("--mode", choices=["cold", "warm"], default="cold")
    parser.add_argument("--runs", type=int, default=None)
    parser.add_argument("--out", type=Path, help="write results as JSON here")
    parser.add_argument("--sites", choices=["live", "local"], default="live",
                        help="live: the ten sites in sites.txt; local: the ten "
                             "deterministic pages in local-sites/ (S-37)")
    parser.add_argument("--threshold", type=float, default=DEFAULT_THRESHOLD,
                        help="compare: the change, in percent, reported as a regression")
    args = parser.parse_args()

    if args.what == "compare":
        if len(args.files) != 2:
            parser.error("compare takes two results files")
        return compare(args.files[0], args.files[1], args.threshold)
    if args.files:
        parser.error(f"unexpected arguments: {' '.join(map(str, args.files))}")
    if args.app is None:
        parser.error("--app is required")

    app = args.app.resolve()
    global SITE_LIST
    SITE_LIST = args.sites
    if not app.exists():
        raise SystemExit(f"no browser at {app}")
    if SYSTEM not in ("Darwin", "Windows", "Linux"):
        raise SystemExit(f"this harness runs on macOS, Windows and Linux, not {SYSTEM}")
    if SYSTEM != "Windows" and shutil.which("ps") is None:
        raise SystemExit("ps not found")
    app_executable(app)

    results: dict = {"environment": environment(app), "measurements": {}}
    print(f"app:     {app}", file=sys.stderr)
    print(f"version: {results['environment']['app_version']}", file=sys.stderr)

    if args.what in ("all", "startup"):
        for mode in (["cold", "warm"] if args.what == "all" else [args.mode]):
            runs = args.runs or 10  # The quality bar (docs/ROADMAP.md): median of 10.
            print(f"\nstartup ({mode}), {runs} runs:", file=sys.stderr)
            results["measurements"][f"startup_{mode}"] = measure_startup(app, mode, runs)

    if args.what in ("all", "memory"):
        runs = args.runs or 5  # The quality bar (docs/ROADMAP.md): median of 5.
        print(f"\nmemory and idle CPU, 10 tabs, {runs} runs "
              f"(each ~{LOAD_SECONDS + IDLE_SECONDS:g}s):", file=sys.stderr)
        memory, cpu = measure_memory(app, runs)
        results["measurements"]["memory_10_tabs"] = memory
        results["measurements"]["idle_cpu_10_tabs"] = cpu

    text = json.dumps(results, indent=2)
    if args.out:
        args.out.write_text(text + "\n", encoding="utf-8")
        print(f"\nwrote {args.out}", file=sys.stderr)
    else:
        print(text)

    problems = []
    for name, m in results["measurements"].items():
        if m.get("median") is None:
            problems.append(f"{name}: no usable samples")
        elif m.get("failures"):
            # A median taken over the runs that happened to survive is not the median
            # the budget is defined against. Publishing it would be worse than failing.
            problems.append(f"{name}: {m['failures']} of "
                            f"{m['runs'] + m['failures']} runs failed")
    if problems:
        print("\nmeasurement is not trustworthy:", file=sys.stderr)
        for p in problems:
            print(f"  {p}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
