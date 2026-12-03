#!/usr/bin/env python3
"""Render docs/banner.png (2400 by 600, top of the README) and docs/preview.png (1800 by 940,
the link preview) from banner.html. Fonts and the chip picture are inlined as data addresses,
because a page opened from a file cannot load them by path. Needs a headless Chromium: pass
its path as the first argument, or set CHROME.
"""
import base64, os, subprocess, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
DOCS = HERE.parent
SIZES = {
    "banner.png": dict(W=1600, H=400, PAD=72, EB=14, H1=72, SUB=20, GAP=10, GAPS=8, GAP2=60, GAP3=22, COLS=4, SGAP=12,
                       SPADY=10, SPADX=14, STAT=30, CAP=13, URL=16, CARDW=420, BAR=11),
    "preview.png": dict(W=1200, H=627, PAD=56, EB=14, H1=76, SUB=21, GAP=12, GAPS=10, GAP2=44, GAP3=24, COLS=2, SGAP=12,
                        SPADY=12, SPADX=16, STAT=34, CAP=14, URL=17, CARDW=470, BAR=12),
}
SCALE = 1.5  # render at 1.5x so the 1600 by 400 layout comes out 2400 by 600, sharp on high-density screens


def data_uri(path, mime):
    return f"data:{mime};base64," + base64.b64encode(Path(path).read_bytes()).decode()


def main():
    chrome = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("CHROME")
    if not chrome:
        sys.exit("usage: render.py <path to headless chromium>  (or set CHROME)")
    font = lambda name: data_uri(HERE / "fonts" / f"{name}.woff2", "font/woff2")
    common = {
        "MONO6": font("ibm-plex-mono-latin-600-normal"), "MONO7": font("ibm-plex-mono-latin-700-normal"),
        "SANS4": font("ibm-plex-sans-latin-400-normal"), "SANS5": font("ibm-plex-sans-latin-500-normal"),
        "SANS6": font("ibm-plex-sans-latin-600-normal"),
        "CHIP": data_uri(DOCS / "img/01_chip.jpg", "image/jpeg"),
    }
    src = (HERE / "banner.html").read_text()
    for out, size in SIZES.items():
        page = src
        for key, value in {**common, **{k: str(v) for k, v in size.items()}}.items():
            page = page.replace("{{" + key + "}}", value)
        with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False) as f:
            f.write(page)
        subprocess.run([chrome, "--headless", "--hide-scrollbars", f"--force-device-scale-factor={SCALE}",
                        f"--window-size={size['W']},{size['H']}", f"--screenshot={DOCS / out}",
                        "file://" + f.name], check=True, capture_output=True)
        os.unlink(f.name)
        print("wrote", DOCS / out)


if __name__ == "__main__":
    main()
