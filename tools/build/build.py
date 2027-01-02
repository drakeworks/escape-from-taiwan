#!/usr/bin/env python3
"""Builds Escape from Taiwan for Linux, Windows and macOS, and checks every build (WP-099, WP-146, WP-148, WP-151).

    python3 tools/build/build.py --godot godot --platform linux|windows|macos|all [--debug] [--no-smoke]

For each platform (D-174, D-212, D-214):
  1. Exports with the preset in export_presets.cfg into exports/<platform>/ (emptied first).
  2. Lists the pack (Godot pack format 2, every file's MD5 checked) and fails if a left-out path is in it
     (demos, documentation, tools, *.md) or a data file the game reads (json, csv, txt) or the main scene is missing.
  3. Linux and Windows: copies CREDITS.md and LICENSE beside the binary. Windows: rewrites the exe's icons in place
     with pefile (rcedit needs Wine; D-214) and reads them back. macOS: checks the bundle (mac_check: Info.plist,
     both slices of the universal binary signed, the executable bit, every sealed file's SHA-256) and adds
     CREDITS.md, LICENSE and "READ ME FIRST - Mac.txt" to the zip.
  4. Writes build_manifest.json: version, checkpoint, commit, each file's size and SHA-256.
  5. Smoke-runs the game headless with --smoke-test: the Linux build itself; for macOS the Mac's pack on the Linux
     template (--main-pack: the pack is the same file everywhere), or on a Mac the app itself. The Windows build is not run here.
Ends with "BUILD: OK" (exit 0) or "BUILD: FAILED" (exit 1).

Needs Godot 4.2.2 and its export templates in ~/.local/share/godot/export_templates/4.2.2.stable/, on a Mac in ~/Library/Application Support/Godot/export_templates/4.2.2.stable/
(linux_*.x86_64, windows_*_x86_64.exe, macos.zip; NEW_SESSION_SETUP section 3), and pefile and Pillow for the
Windows icon (pip install pefile pillow --break-system-packages).

WP-151 (D-217): rewritten at checkpoint 0201 from D-174, D-212 and D-214 after the original was lost (KI-050).
"""
import argparse
import datetime
import glob
import hashlib
import io
import json
import os
import plistlib
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import time
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TEMPLATES = os.path.expanduser("~/Library/Application Support/Godot/export_templates/4.2.2.stable" if sys.platform == "darwin" else "~/.local/share/godot/export_templates/4.2.2.stable")

# platform: (preset name, export path)
PLATFORMS = {
    "linux": ("Linux", "exports/linux/EscapeFromTaiwan.x86_64"),
    "windows": ("Windows", "exports/windows/EscapeFromTaiwan.exe"),
    "macos": ("macOS", "exports/macos/EscapeFromTaiwan-macOS.zip"),
}
# Folders the game ships from, and what the presets' exclude filter leaves out (test_eft_export keeps them in step).
SHIPPED = ["game", "framework", "modules", "taipei101", "assets", "addons"]
LEFT_OUT = ["demo/", "modules/cogito_kit/demo_scenes/", "documentation/", "docs/", "tools/", "taipei101/tools/"]
DATA_EXT = (".json", ".csv", ".txt")
MAIN_SCENE = "res://game/menus/eft_main_menu.tscn"
ICON = "game/assets/branding/eft_icon.png"
MAC_README = "tools/build/mac_readme.txt"
MAC_README_NAME = "READ ME FIRST - Mac.txt"
BUNDLE_ID = "com.escapefromtaiwan.game"
SMOKE_TIMEOUT = 600


class BuildError(Exception):
    pass


def log(msg=""):
    print(msg, flush=True)


def sha256_of(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def project_setting(key, default=""):
    """A string setting from project.godot, e.g. 'config/version' under [application]."""
    with open(os.path.join(ROOT, "project.godot"), encoding="utf-8") as f:
        m = re.search(r'^%s="([^"]*)"' % re.escape(key), f.read(), re.M)
    return m.group(1) if m else default


def checkpoint_number():
    """The newest version in the changelog, e.g. '0285'. (CHECKPOINT_MANIFEST.md names the last ZIP, which may be many versions old: D-307.)"""
    try:
        with open(os.path.join(ROOT, "documentation", "progress", "CHANGELOG.md"), encoding="utf-8") as f:
            m = re.search(r"^## Version (\d{4})\b", f.read(), re.M)
        return m.group(1) if m else "unknown"
    except OSError:
        return "unknown"


def git_commit():
    try:
        out = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, capture_output=True, text=True, timeout=20)
        if out.returncode != 0:
            return "none"
        dirty = subprocess.run(["git", "status", "--porcelain"], cwd=ROOT, capture_output=True, text=True, timeout=60)
        return out.stdout.strip() + ("-dirty" if dirty.stdout.strip() else "")
    except (OSError, subprocess.SubprocessError):
        return "none"


# --- The pack -------------------------------------------------------------------------------------------------

PACK_DIR_ENCRYPTED = 1


def read_pack(path, check_md5=True):
    """Lists a Godot pack (format 2): {res path: size}. Raises BuildError on a bad header or a wrong MD5."""
    files = {}
    with open(path, "rb") as f:
        if f.read(4) != b"GDPC":
            raise BuildError("%s is not a Godot pack" % path)
        fmt, major, minor, patch, flags = struct.unpack("<5I", f.read(20))
        if fmt != 2:
            raise BuildError("%s: pack format %d, expected 2" % (path, fmt))
        if flags & PACK_DIR_ENCRYPTED:
            raise BuildError("%s: the directory is encrypted" % path)
        (file_base,) = struct.unpack("<Q", f.read(8))
        f.read(16 * 4)
        (count,) = struct.unpack("<I", f.read(4))
        entries = []
        for _ in range(count):
            (n,) = struct.unpack("<I", f.read(4))
            name = f.read(n).rstrip(b"\0").decode("utf-8")
            offset, size = struct.unpack("<QQ", f.read(16))
            md5 = f.read(16)
            f.read(4)  # flags
            offset += file_base  # Godot 4.2: entry offsets are relative to the file base
            entries.append((name, offset, size, md5))
        for name, offset, size, md5 in entries:
            files[name] = size
            if check_md5:
                f.seek(offset)
                h = hashlib.md5()
                left = size
                while left:
                    chunk = f.read(min(left, 1 << 20))
                    if not chunk:
                        raise BuildError("%s: %s runs past the end of the pack" % (path, name))
                    h.update(chunk)
                    left -= len(chunk)
                if h.digest() != md5:
                    raise BuildError("%s: %s fails its MD5" % (path, name))
    return {"files": files, "version": "%d.%d.%d" % (major, minor, patch), "format": fmt}


def shipped_data_files():
    """Every json, csv and txt under a shipped folder that is not left out, as res:// paths."""
    out = []
    for top in SHIPPED:
        for dirpath, dirnames, filenames in os.walk(os.path.join(ROOT, top)):
            dirnames[:] = [d for d in dirnames if not d.startswith(".")]
            rel_dir = os.path.relpath(dirpath, ROOT).replace(os.sep, "/")
            for fn in filenames:
                rel = rel_dir + "/" + fn
                if fn.endswith(DATA_EXT) and not any(rel.startswith(p) for p in LEFT_OUT):
                    out.append("res://" + rel)
    return sorted(out)


def check_pack(path):
    """Checks a pack's contents; returns (file count, size, problems)."""
    pack = read_pack(path)
    files = pack["files"]
    problems = []
    left_out = [p for p in files if p.startswith("res://") and
                (any(p[6:].startswith(x) for x in LEFT_OUT) or p.endswith(".md"))]
    if left_out:
        problems.append("%d left-out files in the pack, e.g. %s" % (len(left_out), left_out[:5]))
    missing = [d for d in shipped_data_files() if d not in files]
    if missing:
        problems.append("%d data files missing from the pack, e.g. %s" % (len(missing), missing[:5]))
    if MAIN_SCENE not in files and MAIN_SCENE + ".remap" not in files:
        problems.append("the main scene %s is not in the pack" % MAIN_SCENE)
    if "res://project.binary" not in files:
        problems.append("project.binary is not in the pack")
    log("  pack: %s, format %d (Godot %s), %d files, %.1f MB; data files checked: %d"
        % (os.path.basename(path), pack["format"], pack["version"], len(files), os.path.getsize(path) / 1e6,
           len(shipped_data_files())))
    return len(files), os.path.getsize(path), problems


# --- Export -----------------------------------------------------------------------------------------------------

def export(godot, preset, out_path, debug):
    out_dir = os.path.dirname(out_path)
    if os.path.isdir(out_dir):
        shutil.rmtree(out_dir)
    os.makedirs(out_dir)
    mode = "--export-debug" if debug else "--export-release"
    t0 = time.time()
    check_lods(godot)
    shutil.rmtree(os.path.join(ROOT, ".godot", "exported"), ignore_errors=True)   # converted afresh: see check_materials
    cmd, env = [godot, "--path", ROOT, mode, preset, out_path], dict(os.environ)
    if sys.platform.startswith("linux") and not env.get("DISPLAY"):
        if shutil.which("xvfb-run"):
            icd = "/usr/share/vulkan/icd.d/lvp_icd.json"
            if os.path.exists(icd):
                env.setdefault("VK_ICD_FILENAMES", icd)
            cmd = ["xvfb-run", "-a", "-s", "-screen 0 640x360x24"] + cmd
        else:
            cmd.insert(1, "--headless")
    if sys.platform == "darwin":          # (a window out of the way of whoever is at the Mac)
        cmd = ["bash", os.path.join(ROOT, "tools/qa/visual/quietly.sh")] + cmd
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=1800, env=env)
    out = p.stdout + p.stderr
    errors = [l for l in out.splitlines() if l.startswith(("ERROR:", "SCRIPT ERROR:"))]
    if p.returncode != 0 or not os.path.exists(out_path):
        tail = "\n".join(out.splitlines()[-30:])
        raise BuildError("export of %s failed (exit %d):\n%s" % (preset, p.returncode, tail))
    log("  export: %s in %.0f s (%d error lines in the export log)" % (os.path.relpath(out_path, ROOT), time.time() - t0, len(errors)))
    for e in errors[:5]:
        log("    " + e)

    check_materials()


def check_lods(godot):
    """The imported models have their levels of detail: a --headless import drops them, and everything is then drawn in full however far away (WP-222)."""
    cmd, env = [godot, "--path", ROOT, "--resolution", "320x240", "--script", "res://tools/build/check_lods.gd"], dict(os.environ)
    if sys.platform.startswith("linux") and not env.get("DISPLAY"):
        if not shutil.which("xvfb-run"):
            log("  levels of detail: not checked (no screen, no xvfb-run)")
            return
        env.setdefault("VK_ICD_FILENAMES", "/usr/share/vulkan/icd.d/lvp_icd.json")
        cmd = ["xvfb-run", "-a", "-s", "-screen 0 320x240x24"] + cmd
    elif sys.platform == "darwin":
        cmd = ["bash", os.path.join(ROOT, "tools", "qa", "visual", "quietly.sh")] + cmd
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=600, env=env)
    said = [l for l in p.stdout.splitlines() if l.startswith("LODS ")]
    if not said or not said[0].startswith("LODS OK"):
        raise BuildError("%s\nImport the project with tools/build/import_project.sh (a headless import loses the levels of detail), then build again." % (said[0] if said else "the models' levels of detail could not be read"))
    log("  " + said[0])


def check_materials():
    """Every value a material has in its .tres or .tscn is in the converted file that goes into the pack. An export without a graphics driver (--headless) cannot compile
    a shader that uses the project's global uniforms, and then writes its materials without a single value: Taipei 101's glass went out so until checkpoint 0261 (WP-220)."""
    lost, seen = [], 0
    for folder, dirs, names in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in (".godot", ".git", "deliveries", "exports", "documentation")]
        for n in names:
            if not n.endswith((".tres", ".tscn")):
                continue
            path = os.path.join(folder, n)
            want = set(re.findall(r"^shader_parameter/(\w+) = ", open(path, encoding="utf-8").read(), re.M))
            if not want:
                continue
            res = "res://" + os.path.relpath(path, ROOT).replace(os.sep, "/")
            made = glob.glob(os.path.join(ROOT, ".godot", "exported", "*", "export-%s-*" % hashlib.md5(res.encode()).hexdigest()))
            if not made:
                continue   # not in the pack
            seen += 1
            data = open(made[0], "rb").read()
            gone = [w for w in want if ("shader_parameter/" + w).encode() not in data]
            if gone:
                lost.append("%s (%d of %d values)" % (res, len(gone), len(want)))
    if lost or not seen:
        raise BuildError("materials that lost their values in the export (was it run without a graphics driver?): %s" % (lost or "none found to check"))
    log("  materials: %d with values of their own, all kept" % seen)



def copy_beside(out_dir):
    for name in ("CREDITS.md", "LICENSE"):
        shutil.copy2(os.path.join(ROOT, name), os.path.join(out_dir, name))


def write_manifest(out_dir, platform, debug, extra):
    files = []
    for fn in sorted(os.listdir(out_dir)):
        p = os.path.join(out_dir, fn)
        if fn != "build_manifest.json" and os.path.isfile(p):
            files.append({"name": fn, "size": os.path.getsize(p), "sha256": sha256_of(p)})
    manifest = {
        "game": project_setting("config/name"),
        "version": project_setting("config/version"),
        "checkpoint": checkpoint_number(),
        "commit": git_commit(),
        "platform": platform,
        "build": "debug" if debug else "release",
        "godot": "4.2.2.stable",
        "built_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "files": files,
    }
    manifest.update(extra)
    with open(os.path.join(out_dir, "build_manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)
        f.write("\n")
    log("  manifest: build_manifest.json (v%s, checkpoint %s, commit %s, %d files)"
        % (manifest["version"], manifest["checkpoint"], manifest["commit"], len(files)))


# --- Smoke run --------------------------------------------------------------------------------------------------

def smoke(cmd, label):
    """Runs the game headless with --smoke-test; returns a problem string or None."""
    t0 = time.time()
    env = dict(os.environ)
    own = tempfile.mkdtemp(prefix="eft_smoke_")          # (a data folder of its own: never the player's saves)
    env["XDG_DATA_HOME"] = own
    if sys.platform == "darwin":
        env["HOME"] = own
    try:
        p = subprocess.run(cmd + ["--headless", "--", "--smoke-test"], capture_output=True, text=True, timeout=SMOKE_TIMEOUT, env=env)
    except subprocess.TimeoutExpired:
        return "smoke run (%s) timed out after %d s" % (label, SMOKE_TIMEOUT)
    finally:
        shutil.rmtree(own, ignore_errors=True)
    out = p.stdout + p.stderr
    lines = out.splitlines()
    script_errors = [l for l in lines if "SCRIPT ERROR" in l]
    engine_errors = [l for l in lines if l.startswith("ERROR:")]
    steps = [l for l in lines if l.startswith("SMOKE ")]
    result = next((l for l in reversed(steps) if l.startswith(("SMOKE OK", "SMOKE FAILED"))), "no SMOKE result")
    log("  smoke (%s): %s; %d steps, %d script errors, %d engine errors, exit %d, %.1f s"
        % (label, result, len(steps), len(script_errors), len(engine_errors), p.returncode, time.time() - t0))
    for l in steps:
        if "FAIL" in l:
            log("    " + l)
    for l in script_errors[:5]:
        log("    " + l)
    # WP-175: the engine errors by kind (the message and the line after it, "at: ..."), most frequent first.
    kinds = {}
    for i, l in enumerate(lines):
        if l.startswith("ERROR:"):
            k = re.sub(r"#-?\d+", "#", l)[:120] + ((" | " + lines[i + 1].strip()[:80]) if i + 1 < len(lines) else "")
            kinds[k] = kinds.get(k, 0) + 1
    for k, n in sorted(kinds.items(), key=lambda kv: -kv[1])[:6]:
        log("    %5d  %s" % (n, k))
    if p.returncode != 0 or not result.startswith("SMOKE OK"):
        return "smoke run (%s) failed: %s" % (label, result)
    if script_errors:
        return "smoke run (%s): %d script errors" % (label, len(script_errors))
    return None


def linux_template(debug):
    return os.path.join(TEMPLATES, "linux_debug.x86_64" if debug else "linux_release.x86_64")


# --- Windows: the exe's icons (D-214) ---------------------------------------------------------------------------

RT_ICON = 3
RT_GROUP_ICON = 14


def _icon_resources(pe):
    """{icon id: data entry} for RT_ICON, and [(group data entry)] for RT_GROUP_ICON."""
    icons, groups = {}, []
    for t in pe.DIRECTORY_ENTRY_RESOURCE.entries:
        if t.id not in (RT_ICON, RT_GROUP_ICON):
            continue
        for e in t.directory.entries:
            for lang in e.directory.entries:
                if t.id == RT_ICON:
                    icons[e.id] = lang.data
                else:
                    groups.append(lang.data)
    return icons, groups


def _bmp_icon(img, header):
    """A 32-bit DIB icon (BITMAPINFOHEADER, bottom-up BGRA, AND mask) of the same layout as [header]."""
    w, h = img.size
    rows = []
    for y in range(h - 1, -1, -1):
        row = bytearray()
        for x in range(w):
            r, g, b, a = img.getpixel((x, y))
            row += bytes((b, g, r, a))
        rows.append(bytes(row))
    mask_stride = ((w + 31) // 32) * 4
    mask = bytearray()
    for y in range(h - 1, -1, -1):
        bits = bytearray(mask_stride)
        for x in range(w):
            if img.getpixel((x, y))[3] == 0:
                bits[x // 8] |= 0x80 >> (x % 8)
        mask += bits
    return header + b"".join(rows) + bytes(mask)


def _png_icon(img, room):
    """A PNG of [img] no longer than [room] bytes: full colour if it fits, else palette-reduced."""
    from PIL import Image
    buf = io.BytesIO()
    img.save(buf, "PNG", optimize=True)
    data = buf.getvalue()
    colours = 256
    while len(data) > room and colours >= 8:
        q = img.quantize(colors=colours, method=Image.Quantize.FASTOCTREE)
        buf = io.BytesIO()
        q.save(buf, "PNG", optimize=True)
        data = buf.getvalue()
        colours //= 2
    if len(data) > room:
        raise BuildError("the 256 px icon does not fit its %d bytes even with %d colours" % (room, colours * 2))
    return data


def _decode_icon(data):
    from PIL import Image
    if data[:8] == b"\x89PNG\r\n\x1a\n":
        return Image.open(io.BytesIO(data)).convert("RGBA")
    size, w, h2, planes, bpp = struct.unpack("<IiiHH", data[:16])
    h = h2 // 2
    if bpp != 32:
        raise BuildError("icon of %d bits per pixel" % bpp)
    img = Image.new("RGBA", (w, h))
    px = data[size:size + w * h * 4]
    for y in range(h):
        for x in range(w):
            i = ((h - 1 - y) * w + x) * 4
            b, g, r, a = px[i:i + 4]
            img.putpixel((x, y), (r, g, b, a))
    return img


def _icon_diff(a, b):
    """Mean absolute difference over RGBA, alpha-weighted colour, 0-255."""
    da, db = a.tobytes(), b.tobytes()
    n = len(da)
    return sum(abs(da[i] - db[i]) for i in range(0, n, 7)) / max(1, len(range(0, n, 7)))


def win_icon(exe, png):
    """Rewrites the Windows exe's icons in place with [png] (D-214). Returns a list of 'size: kind' strings."""
    import pefile
    from PIL import Image
    src = Image.open(png).convert("RGBA")
    pe = pefile.PE(exe)
    icons, groups = _icon_resources(pe)
    if not icons or not groups:
        raise BuildError("the exe has no icon resources")
    new_sizes = {}
    done = []
    for icon_id, entry in sorted(icons.items()):
        rva, size = entry.struct.OffsetToData, entry.struct.Size
        old = pe.get_data(rva, size)
        off = pe.get_offset_from_rva(rva)
        if old[:8] == b"\x89PNG\r\n\x1a\n":
            w, h = struct.unpack(">II", old[16:24])
            data = _png_icon(src.resize((w, h), Image.LANCZOS), size)
            kind = "png"
        else:
            hsize, w, h2, planes, bpp = struct.unpack("<IiiHH", old[:16])
            h = h2 // 2
            if bpp != 32:
                raise BuildError("icon %d is %d bits per pixel; only 32-bit icons are rewritten" % (icon_id, bpp))
            data = _bmp_icon(src.resize((w, h), Image.LANCZOS), old[:hsize])
            if len(data) != size:
                raise BuildError("icon %d: %d bytes for a %d byte room" % (icon_id, len(data), size))
            kind = "bmp"
        pe.set_bytes_at_offset(off, bytes(data) + bytes(size - len(data)))
        entry.struct.Size = len(data)
        new_sizes[icon_id] = len(data)
        done.append("%d px %s" % (w, kind))
    for g in groups:
        rva, size = g.struct.OffsetToData, g.struct.Size
        off = pe.get_offset_from_rva(rva)
        d = bytearray(pe.get_data(rva, size))
        count = struct.unpack("<H", d[4:6])[0]
        for i in range(count):
            base = 6 + i * 14
            nid = struct.unpack("<H", d[base + 12:base + 14])[0]
            if nid in new_sizes:
                d[base + 8:base + 12] = struct.pack("<I", new_sizes[nid])
        pe.set_bytes_at_offset(off, bytes(d))
    pe.OPTIONAL_HEADER.CheckSum = pe.generate_checksum()
    data = pe.write()
    pe.close()
    with open(exe, "wb") as f:
        f.write(data)
    # Read back: every icon decodes and matches the new picture.
    pe = pefile.PE(exe)
    icons, groups = _icon_resources(pe)
    worst = 0.0
    for icon_id, entry in sorted(icons.items()):
        img = _decode_icon(pe.get_data(entry.struct.OffsetToData, entry.struct.Size))
        worst = max(worst, _icon_diff(img, src.resize(img.size, Image.LANCZOS)))
    for g in groups:
        d = pe.get_data(g.struct.OffsetToData, g.struct.Size)
        for i in range(struct.unpack("<H", d[4:6])[0]):
            base = 6 + i * 14
            nbytes, nid = struct.unpack("<IH", d[base + 8:base + 14])
            if icons[nid].struct.Size != nbytes:
                raise BuildError("the icon group's size for icon %d is wrong" % nid)
    pe.close()
    if worst > 6.0:
        raise BuildError("an icon read back differs from the new picture (mean %.1f)" % worst)
    log("  icon: %d icons rewritten (%s); read back, all match the new icon (worst mean difference %.2f)"
        % (len(done), ", ".join(done), worst))
    return done


# --- macOS: the bundle (D-212) -----------------------------------------------------------------------------------

CPU = {0x01000007: "x86_64", 0x0100000C: "arm64"}
LC_CODE_SIGNATURE = 0x1D


def _slice_signed(data):
    """True when a 64-bit Mach-O slice carries an embedded code signature."""
    magic, cputype, _, _, ncmds, sizeofcmds = struct.unpack("<IiiIII", data[:24])
    if magic != 0xFEEDFACF:
        return False
    off = 32
    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack("<II", data[off:off + 8])
        if cmd == LC_CODE_SIGNATURE:
            dataoff, datasize = struct.unpack("<II", data[off + 8:off + 16])
            return datasize > 0 and dataoff + datasize <= len(data) and data[dataoff:dataoff + 4] == b"\xfa\xde\x0c\xc0"
        off += cmdsize
    return False


def mac_check(zip_path, work):
    """Checks the Mac zip's bundle; returns (the pack's path in [work], facts, problems)."""
    problems = []
    facts = {}
    z = zipfile.ZipFile(zip_path)
    names = z.namelist()
    apps = sorted({n.split("/")[0] for n in names if n.split("/")[0].endswith(".app")})
    if len(apps) != 1:
        raise BuildError("the zip holds %d .app bundles: %s" % (len(apps), apps))
    app = apps[0]
    facts["app"] = app
    z.extractall(work)
    contents = os.path.join(work, app, "Contents")
    with open(os.path.join(contents, "Info.plist"), "rb") as f:
        info = plistlib.load(f)
    version = project_setting("config/version")
    want = {"CFBundleIdentifier": BUNDLE_ID, "LSApplicationCategoryType": "public.app-category.games",
            "LSMinimumSystemVersion": "10.15", "NSHighResolutionCapable": True,
            "CFBundleShortVersionString": version}
    for k, v in want.items():
        if info.get(k) != v:
            problems.append("Info.plist %s is %r, expected %r" % (k, info.get(k), v))
    exe_name = info.get("CFBundleExecutable", "")
    exe_rel = "%s/Contents/MacOS/%s" % (app, exe_name)
    facts["exe"] = exe_name
    if exe_rel not in names:
        problems.append("the executable %s is not in the zip" % exe_rel)
    else:
        mode = (z.getinfo(exe_rel).external_attr >> 16) & 0o777
        if not mode & 0o111:
            problems.append("the executable has no executable bit (mode %o)" % mode)
        facts["exe_mode"] = "%o" % mode
        with open(os.path.join(work, exe_rel), "rb") as f:
            binary = f.read()
        os.chmod(os.path.join(work, exe_rel), 0o755)          # (Python's unzipping drops it)
        arches = []
        if struct.unpack(">I", binary[:4])[0] == 0xCAFEBABE:
            (n,) = struct.unpack(">I", binary[4:8])
            for i in range(n):
                cputype, _, offset, size, _ = struct.unpack(">iiIII", binary[8 + i * 20:28 + i * 20])
                arches.append((CPU.get(cputype & 0xFFFFFFFF, hex(cputype)), _slice_signed(binary[offset:offset + size])))
        else:
            problems.append("the executable is not a universal binary")
        facts["slices"] = arches
        if sorted(a for a, _ in arches) != ["arm64", "x86_64"]:
            problems.append("the slices are %s, expected arm64 and x86_64" % [a for a, _ in arches])
        unsigned = [a for a, s in arches if not s]
        if unsigned:
            problems.append("slices without a code signature: %s" % unsigned)
    # Seals: every sealed file's SHA-256 against _CodeSignature/CodeResources.
    cr = os.path.join(contents, "_CodeSignature", "CodeResources")
    if not os.path.exists(cr):
        problems.append("no _CodeSignature/CodeResources")
    else:
        with open(cr, "rb") as f:
            seals = plistlib.load(f).get("files2", {})
        checked, bad = 0, []
        for rel, v in seals.items():
            if isinstance(v, dict) and "symlink" in v:
                continue
            digest = v.get("hash2") if isinstance(v, dict) else None
            p = os.path.join(contents, rel)
            if digest is None:
                continue
            if not os.path.exists(p):
                if not (isinstance(v, dict) and v.get("optional")):
                    bad.append(rel + " (missing)")
                continue
            with open(p, "rb") as f:
                if hashlib.sha256(f.read()).digest() != digest:
                    bad.append(rel)
            checked += 1
        facts["sealed"] = checked
        if checked == 0:
            problems.append("CodeResources seals no files")
        if bad:
            problems.append("%d sealed files do not match: %s" % (len(bad), bad[:5]))
    icns = [n for n in names if n.startswith(app + "/Contents/Resources/") and n.endswith(".icns")]
    if not icns:
        problems.append("no .icns in Contents/Resources")
    else:
        from PIL import Image
        ic = Image.open(os.path.join(work, icns[0]))
        ic.load()
        ic = ic.convert("RGBA")
        ref = Image.open(os.path.join(ROOT, ICON)).convert("RGBA").resize(ic.size, Image.LANCZOS)
        facts["icns"] = (ic.size[0], _icon_diff(ic, ref))
        if facts["icns"][1] > 6.0:
            problems.append("the app's icon.icns is not the game's icon (mean difference %.1f)" % facts["icns"][1])
    packs = [n for n in names if n.startswith(app + "/Contents/Resources/") and n.endswith(".pck")]
    if len(packs) != 1:
        raise BuildError("the bundle holds %d packs" % len(packs))
    log("  bundle: %s, %s, Info.plist v%s, slices %s, executable mode %s, %d sealed files checked, icon.icns %s"
        % (app, info.get("CFBundleIdentifier"), info.get("CFBundleShortVersionString"),
           " + ".join("%s %s" % (a, "signed" if s else "UNSIGNED") for a, s in facts.get("slices", [])),
           facts.get("exe_mode", "?"), facts.get("sealed", 0),
           "%d px, the game's icon (mean difference %.2f)" % facts["icns"] if "icns" in facts else "missing"))
    return os.path.join(work, packs[0]), facts, problems


def mac_add_files(zip_path):
    with zipfile.ZipFile(zip_path, "a", zipfile.ZIP_DEFLATED) as z:
        have = set(z.namelist())
        for src, name in (("CREDITS.md", "CREDITS.md"), ("LICENSE", "LICENSE"), (MAC_README, MAC_README_NAME)):
            if name not in have:
                z.write(os.path.join(ROOT, src), name)
    log("  zip: added CREDITS.md, LICENSE and %s" % MAC_README_NAME)


# --- The platforms ----------------------------------------------------------------------------------------------

def build(platform, godot, debug, run_smoke):
    preset, rel = PLATFORMS[platform]
    out_path = os.path.join(ROOT, rel)
    out_dir = os.path.dirname(out_path)
    log("== %s (%s, %s)" % (platform, preset, "debug" if debug else "release"))
    export(godot, preset, out_path, debug)
    problems = []
    extra = {}
    if platform in ("linux", "windows"):
        pck = os.path.splitext(out_path)[0] + ".pck"
        if not os.path.exists(pck):
            raise BuildError("no pack beside the binary: %s" % pck)
        count, size, p = check_pack(pck)
        problems += p
        extra["pack"] = {"files": count, "bytes": size}
        copy_beside(out_dir)
        if platform == "windows":
            extra["icons"] = win_icon(out_path, os.path.join(ROOT, ICON))
        write_manifest(out_dir, platform, debug, extra)
        if platform == "linux" and run_smoke:
            s = smoke([out_path], "the Linux build")
            if s:
                problems.append(s)
        elif platform == "windows":
            log("  smoke: not run (no Windows here; the pack is the one checked above)")
    else:
        work = tempfile.mkdtemp(prefix="eft_mac_")
        try:
            pck, facts, p = mac_check(out_path, work)
            problems += p
            count, size, p = check_pack(pck)
            problems += p
            extra["pack"] = {"files": count, "bytes": size}
            extra["bundle"] = {"app": facts.get("app"), "slices": [a for a, _ in facts.get("slices", [])],
                               "sealed_files": facts.get("sealed", 0)}
            if run_smoke:
                if sys.platform == "darwin":
                    s = smoke([os.path.join(work, facts["app"], "Contents", "MacOS", facts["exe"])], "the Mac app itself")
                else:
                    s = smoke([linux_template(debug), "--main-pack", pck], "the Mac pack on the Linux template")
                if s:
                    problems.append(s)
        finally:
            shutil.rmtree(work, ignore_errors=True)
        mac_add_files(out_path)
        write_manifest(out_dir, platform, debug, extra)
    for pr in problems:
        log("  PROBLEM: " + pr)
    log("  %s: %s" % (platform, "OK" if not problems else "%d problems" % len(problems)))
    return problems


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    ap.add_argument("--platform", default="all", choices=list(PLATFORMS) + ["all"])
    ap.add_argument("--debug", action="store_true", help="export with the debug templates")
    ap.add_argument("--no-smoke", action="store_true", help="skip the smoke runs")
    args = ap.parse_args()
    platforms = list(PLATFORMS) if args.platform == "all" else [args.platform]
    missing = []
    for platform in platforms:
        need = {"linux": ["linux_release.x86_64", "linux_debug.x86_64"],
                "windows": ["windows_release_x86_64.exe", "windows_debug_x86_64.exe"],
                "macos": ["macos.zip"] + ([] if sys.platform == "darwin" else ["linux_release.x86_64", "linux_debug.x86_64"])}[platform]
        need = [n for n in need if ("debug" in n) == args.debug or n == "macos.zip"]
        missing += [n for n in need if not os.path.exists(os.path.join(TEMPLATES, n))]
    if missing:
        log("BUILD: FAILED (export templates missing in %s: %s; NEW_SESSION_SETUP section 3)" % (TEMPLATES, sorted(set(missing))))
        return 1
    if set(platforms) & {"windows", "macos"}:   # their icons are checked after minutes of exporting: better said now
        try:
            import PIL  # noqa: F401
        except ImportError:
            log("BUILD: FAILED (this Python has no Pillow: pip install pillow, or another python3 that has it)")
            return 1
    log("Escape from Taiwan v%s, checkpoint %s, commit %s" % (project_setting("config/version"), checkpoint_number(), git_commit()))
    t0 = time.time()
    failed = {}
    for platform in platforms:
        try:
            problems = build(platform, args.godot, args.debug, not args.no_smoke)
        except BuildError as e:
            log("  ERROR: %s" % e)
            problems = [str(e)]
        if problems:
            failed[platform] = problems
    log("")
    if failed:
        log("BUILD: FAILED (%s) in %.0f s" % (", ".join(failed), time.time() - t0))
        return 1
    log("BUILD: OK (%s) in %.0f s" % (", ".join(platforms), time.time() - t0))
    return 0


if __name__ == "__main__":
    sys.exit(main())
