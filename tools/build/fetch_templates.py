#!/usr/bin/env python3
"""Fetches only the Godot 4.2.2 export templates the builds need, by HTTP range requests on the release's .tpz
(a zip of 895 MB), and checks each file's CRC (WP-151; the method of D-212).

    python3 tools/build/fetch_templates.py            # release and debug for Linux and Windows, and macos.zip
    python3 tools/build/fetch_templates.py --release  # release templates and macos.zip only

    python3 tools/build/fetch_templates.py --only macos.zip version.txt   # enough to build the Mac app on a Mac

Into Godot's own folder for them (Linux ~/.local/share/godot, a Mac ~/Library/Application Support/Godot; or $EFT_TEMPLATES)/export_templates/4.2.2.stable/ (about 360 MB with the debug templates).
"""
import argparse
import io
import os
import sys
import urllib.request
import zipfile
import zlib

URL = "https://github.com/godotengine/godot/releases/download/4.2.2-stable/Godot_v4.2.2-stable_export_templates.tpz"
DEST = os.environ.get("EFT_TEMPLATES") or os.path.expanduser("~/Library/Application Support/Godot/export_templates/4.2.2.stable" if sys.platform == "darwin" else "~/.local/share/godot/export_templates/4.2.2.stable")
RELEASE = ["version.txt", "linux_release.x86_64", "windows_release_x86_64.exe", "macos.zip"]
DEBUG = ["linux_debug.x86_64", "windows_debug_x86_64.exe"]


class HttpFile(io.RawIOBase):
    """A seekable read-only file over HTTP range requests."""

    def __init__(self, url):
        r = urllib.request.urlopen(urllib.request.Request(url, method="HEAD"), timeout=60)
        self.url = r.geturl()
        self.size = int(r.headers["Content-Length"])
        self.pos = 0

    def seekable(self):
        return True

    def readable(self):
        return True

    def tell(self):
        return self.pos

    def seek(self, off, whence=0):
        self.pos = off if whence == 0 else self.pos + off if whence == 1 else self.size + off
        return self.pos

    def read(self, n=-1):
        if n < 0:
            n = self.size - self.pos
        if n == 0 or self.pos >= self.size:
            return b""
        end = min(self.size, self.pos + n) - 1
        req = urllib.request.Request(self.url, headers={"Range": "bytes=%d-%d" % (self.pos, end)})
        data = urllib.request.urlopen(req, timeout=300).read()
        self.pos += len(data)
        return data

    def readinto(self, b):
        d = self.read(len(b))
        b[:len(d)] = d
        return len(d)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--release", action="store_true", help="skip the debug templates")
    ap.add_argument("--only", nargs="*", help="these files only, e.g. macos.zip version.txt")
    args = ap.parse_args()
    want = args.only or RELEASE + ([] if args.release else DEBUG)
    os.makedirs(DEST, exist_ok=True)
    z = zipfile.ZipFile(io.BufferedReader(HttpFile(URL), buffer_size=1 << 22))
    names = {os.path.basename(n): n for n in z.namelist()}
    bad = 0
    for w in want:
        out = os.path.join(DEST, w)
        info = z.getinfo(names[w])
        if os.path.exists(out) and os.path.getsize(out) == info.file_size:
            with open(out, "rb") as f:
                if zlib.crc32(f.read()) == info.CRC:
                    print("%s: already here" % w)
                    continue
        crc = 0
        with z.open(info) as src, open(out, "wb") as dst:
            for chunk in iter(lambda: src.read(1 << 22), b""):
                crc = zlib.crc32(chunk, crc)
                dst.write(chunk)
        if w.endswith(("x86_64", ".exe")):
            os.chmod(out, 0o755)
        ok = crc == info.CRC
        bad += not ok
        print("%s: %d bytes, CRC %s" % (w, info.file_size, "ok" if ok else "WRONG"))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
