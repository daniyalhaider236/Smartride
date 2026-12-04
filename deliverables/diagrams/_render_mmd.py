"""Render all .mmd files to PNG via mermaid.ink (no local install needed).

mermaid.ink rejects `scale` unless an explicit width/height is also given, so a
per-diagram WIDTHS table sets the raster width; height follows the aspect ratio.
"""
import base64
import glob
import os
import sys
import time
import urllib.request
from urllib.error import HTTPError

OUT = os.path.dirname(os.path.abspath(__file__))

WIDTHS = {
    "fig_3_1_1_usecase": 1600,
    "fig_3_4_1_architecture": 2200,
    "fig_3_5_1_class": 1900,
    "fig_3_5_2_class_services": 1900,
    "fig_3_5_3_class_services": 2100,
    "fig_3_6_1_erd": 1900,
    "fig_3_6_2_erd_rides": 1900,
    "fig_3_6_3_erd_operational": 2000,
    "fig_3_7_1_collaboration": 1800,
    "fig_5_1_1_wbs": 1900,
    "fig_5_1_2_gantt": 1900,
    "fig_5_1_3_gantt_mobile": 1900,
}
DEFAULT_WIDTH = 1400


def render(name, src, attempts=3):
    b64 = base64.urlsafe_b64encode(src.encode("utf-8")).decode("ascii")
    width = WIDTHS.get(name, DEFAULT_WIDTH)
    url = f"https://mermaid.ink/img/{b64}?type=png&bgColor=FFFFFF&width={width}"
    last = None
    for i in range(attempts):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
            with urllib.request.urlopen(req, timeout=90) as resp:
                data = resp.read()
            if len(data) < 2000 or not data.startswith(b"\x89PNG"):
                raise RuntimeError(f"suspicious payload {len(data)} bytes")
            return data
        except Exception as e:
            last = e
            time.sleep(2 + 3 * i)
    raise last


def main():
    only = sys.argv[1:] or None
    ok, fail = 0, []
    for path in sorted(glob.glob(os.path.join(OUT, "*.mmd"))):
        name = os.path.splitext(os.path.basename(path))[0]
        if only and name not in only:
            continue
        src = open(path, encoding="utf-8").read()
        try:
            data = render(name, src)
            open(os.path.join(OUT, name + ".png"), "wb").write(data)
            ok += 1
            print(f"OK   {name}.png ({len(data)//1024} KB)")
        except Exception as e:
            fail.append(name)
            print(f"FAIL {name}: {e}")
        sys.stdout.flush()
    print(f"\nRendered {ok}, failed {len(fail)}")
    if fail:
        print("Failed:", ", ".join(fail))
    return 1 if fail else 0


if __name__ == "__main__":
    sys.exit(main())
