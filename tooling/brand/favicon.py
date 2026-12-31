"""The default favicon: Tabler's world-www icon (MIT, branding/favicon/LICENSE-tabler-icons).

Chromium draws IDR_DEFAULT_FAVICON for a page with no icon of its own -- a tab's row, a
bookmark, a history entry, the command bar -- and IDR_DEFAULT_FAVICON_DARK on a dark
ground. Both are PNGs at 16, 32 and 64 px for 1x and twice that for 2x. This renders them
from branding/favicon/world-www.svg in the colours of the globe they replace, so the
contrast against every ground stays what it was.

favicon_ntp.png is the row's icon of the New Tab page, of a split's "Choose a tab" and of
What's New: the mark in one colour, that of the logo it replaces, which the browser turns
light on a dark ground.

Usage:
  python3 tooling/brand/favicon.py            # writes branding/favicon/scaled_{100,200}/

Needs rsvg-convert (librsvg; `brew install librsvg` on the Mac).
"""
import pathlib
import subprocess
import sys

import mark

ROOT = pathlib.Path(__file__).resolve().parents[2]
SOURCE = ROOT / "branding" / "favicon" / "world-www.svg"
OUT = ROOT / "branding" / "favicon"
# The replaced globe's own colours (ui/resources default_favicon*.png).
COLOURS = {"": "#5F6368", "_dark": "#9AA0A6"}
# File suffix -> size at 1x.
SIZES = {"": 16, "_32": 32, "_64": 64}
NTP_COLOUR = "#3C4043"


def render(svg: str, target: pathlib.Path, size: int) -> None:
    subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size), "-o", str(target)],
                   input=svg.encode(), check=True)
    print(target.relative_to(ROOT))


def ntp_svg() -> str:
    # The mark alone, a sixteenth of the icon free around its height.
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="11.5 12.5 97 97">'
            + mark.mark(arch=NTP_COLOUR, hearth=NTP_COLOUR) + "</svg>")


def main() -> int:
    svg = SOURCE.read_text()
    for scale_dir, factor in (("scaled_100", 1), ("scaled_200", 2)):
        (OUT / scale_dir).mkdir(parents=True, exist_ok=True)
        for scheme, colour in COLOURS.items():
            coloured = svg.replace('stroke="currentColor"', f'stroke="{colour}"')
            for suffix, size in SIZES.items():
                render(coloured, OUT / scale_dir / f"default_favicon{scheme}{suffix}.png",
                       size * factor)
        render(ntp_svg(), OUT / scale_dir / "favicon_ntp.png", 16 * factor)
    return 0


if __name__ == "__main__":
    sys.exit(main())
