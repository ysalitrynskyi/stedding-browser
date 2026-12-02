#!/usr/bin/env python3
"""Runs a test binary under Chromium's testing/xvfb.py on a screen of
STEDDING_XVFB_WHD (default 1600x1000x24) instead of xvfb.py's 1280x800. Five of
Stedding's browser tests read the screen's size (2026-12-01): at 1280x800 and
1440x900 the rail's rows are too short for SidebarColumnTest, SidebarClickTest
and TabDropTest's rail drop; at 1680x1050 and 1920x1080 a row is no longer off
screen for HoverCardPictureTest, or the second window lies elsewhere for
TabPressDragB24Test. 1600x1000 suits all five (docs/HANDOFF.md, "The Linux
build"; BACKLOG S-216). tooling/dev runs it through
depot_tools' vpython3 with the checkout's .vpython3 spec, for psutil.

  xvfb-run.py <binary> [args...] [--use-xvfb]

CHROMIUM_SRC names the checkout's src.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.environ["CHROMIUM_SRC"], "testing"))
import xvfb  # noqa: E402

sys.exit(
    xvfb.run_executable(
        sys.argv[1:],
        os.environ.copy(),
        xvfb_whd=os.environ.get("STEDDING_XVFB_WHD", "1600x1000x24"),
    ))
