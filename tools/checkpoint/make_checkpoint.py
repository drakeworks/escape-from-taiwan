#!/usr/bin/env python3
"""Create and verify an Escape from Taiwan checkpoint ZIP (complete project snapshot).

Usage (from the project root):
    python3 tools/checkpoint/make_checkpoint.py --number 2 [--godot /path/to/godot] [--out deliveries]
                                                [--staging] [--keep-extract]

What it does
  1. Collects every project file except regenerable or local data (see EXCLUDE_*).
  2. Writes deliveries/EscapeFromTaiwan_Checkpoint_NNNN.zip with a top-level folder EscapeFromTaiwan/.
     Refuses to overwrite an existing archive (checkpoints are never replaced).
  3. Verifies: zip CRC test, file count, required files present, CHECKPOINT_MANIFEST.md names the same
     checkpoint number, full extraction to a temporary folder.
  4. With --godot: imports the extracted project headless and runs res://tools/qa/check_project.tscn
     (parses every script, loads every scene/resource) on the extracted copy.
  5. Prints a summary (size, SHA-256, file count, verification results) and writes it next to the ZIP
     as <zip>.verify.txt. Exit code 0 only if every verification step passed.

--staging writes EscapeFromTaiwan_Checkpoint_NNNN_staging.zip (for a pre-check before the final
documentation update); staging archives may be overwritten.
"""
import argparse, hashlib, os, re, shutil, subprocess, sys, tempfile, time, zipfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
PREFIX = "EscapeFromTaiwan/"
EXCLUDE_DIRS = {".git", ".godot", ".import", ".qa_logs", "deliveries", "__pycache__", ".mono", ".vscode", ".idea"}
# Export output, excluded at the project root only. Excluded by name anywhere (before 0200), "build" also took
# tools/build/ (build.py, the Mac read-me) out of every checkpoint from 0161 to 0199 (KI-050).
EXCLUDE_ROOT_DIRS = {"build", "exports"}
EXCLUDE_SUFFIXES = (".pyc", ".tmp", ".translation", ".zip", ".log")
# Archives the game itself reads: kept although .zip files are left out (the test menu's chapters were lost from 0265 so).
KEEP_FILES = {"game/debug/chapters.zip"}
EXCLUDE_FILES = {"export.cfg", ".DS_Store", "Thumbs.db"}
REQUIRED = [
    "project.godot", "CHECKPOINT_MANIFEST.md", "AGENTS.md",
    # The build tooling (WP-151; KI-050: lost from 0161 to 0200 by a name-wide exclusion).
    "export_presets.cfg", "tools/build/build.py", "tools/build/mac_readme.txt",
    "documentation/project/PROJECT_OVERVIEW.md", "documentation/project/GAME_DESIGN_DOCUMENT.md",
    "documentation/project/TECHNICAL_ARCHITECTURE.md", "documentation/project/CURRENT_PROJECT_STATE.md",
    "documentation/project/PROJECT_DECISIONS.md", "documentation/roadmap/MASTER_ROADMAP.md",
    "documentation/roadmap/DEVELOPMENT_PHASES.md", "documentation/roadmap/WORK_PACKAGE_REGISTER.md",
    "documentation/roadmap/DEPENDENCY_MAP.md", "documentation/roadmap/RELEASE_MILESTONES.md",
    "documentation/development/DEVELOPMENT_RULES.md", "documentation/development/AI_SESSION_PROTOCOL.md",
    "documentation/development/TESTING_STRATEGY.md", "documentation/development/QUALITY_STANDARDS.md",
    "documentation/development/ASSET_AND_CONTENT_PIPELINE.md", "documentation/progress/DEVELOPMENT_LOG.md",
    "documentation/progress/CHANGELOG.md", "documentation/progress/KNOWN_ISSUES.md",
    "documentation/progress/NEXT_SESSION_HANDOVER.md", "documentation/templates/WORK_PACKAGE_TEMPLATE.md",
    "documentation/templates/SESSION_REPORT_TEMPLATE.md", "documentation/templates/HANDOVER_TEMPLATE.md",
    "game/debug/chapters.zip", "tools/qa/run_checks.sh", "framework/player/player_controller.gd",
]


def collect():
    files = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = sorted(d for d in dirnames if d not in EXCLUDE_DIRS
                             and not (dirpath == ROOT and d in EXCLUDE_ROOT_DIRS))
        for f in sorted(filenames):
            rel = os.path.relpath(os.path.join(dirpath, f), ROOT).replace(os.sep, "/")
            if f in EXCLUDE_FILES or (f.endswith(EXCLUDE_SUFFIXES) and rel not in KEEP_FILES):
                continue
            full = os.path.join(dirpath, f)
            if os.path.islink(full):
                continue
            files.append(os.path.relpath(full, ROOT).replace(os.sep, "/"))
    return files


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def run(cmd, cwd, timeout):
    p = subprocess.run(cmd, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=timeout)
    return p.returncode, p.stdout


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--number", type=int, required=True)
    ap.add_argument("--godot", default=os.environ.get("GODOT", ""))
    ap.add_argument("--out", default=os.path.join(ROOT, "deliveries"))
    ap.add_argument("--staging", action="store_true")
    ap.add_argument("--keep-extract", action="store_true")
    a = ap.parse_args()

    name = "EscapeFromTaiwan_Checkpoint_%04d%s.zip" % (a.number, "_staging" if a.staging else "")
    os.makedirs(a.out, exist_ok=True)
    zpath = os.path.join(a.out, name)
    if os.path.exists(zpath) and not a.staging:
        print("REFUSED: %s already exists. Checkpoints are never overwritten; use the next number." % zpath)
        return 2

    manifest = open(os.path.join(ROOT, "CHECKPOINT_MANIFEST.md"), encoding="utf-8").read()
    m = re.search(r"Checkpoint number[^0-9]*(\d+)", manifest)
    manifest_ok = bool(m) and int(m.group(1)) == a.number

    files = collect()
    t0 = time.time()
    with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for f in files:
            z.write(os.path.join(ROOT, f), PREFIX + f)
    report = ["Checkpoint: %s" % name, "Created: %s" % time.strftime("%Y-%m-%d %H:%M:%S"),
              "Files: %d" % len(files), "Size: %.1f MB" % (os.path.getsize(zpath) / 1e6), "SHA-256: %s" % sha256(zpath)]
    ok = True
    # WP-183 (D-250): evidence stays small. A warning, not a failure: the checkpoint is still verified.
    ev = os.path.join(ROOT, "documentation", "progress", "evidence", "cp%04d" % a.number)
    ev_size = sum(os.path.getsize(os.path.join(d, f)) for d, _, fs in os.walk(ev) for f in fs) if os.path.isdir(ev) else 0
    big_png = [f for f in files if f.startswith("documentation/") and f.endswith(".png") and os.path.getsize(os.path.join(ROOT, f)) > 200 * 1024]
    report.append("Evidence for this checkpoint: %.2f MB%s" % (ev_size / 1e6, "  WARNING: over 1 MB" if ev_size > 1e6 else ""))
    if big_png:
        report.append("WARNING: %d PNGs over 200 KB in documentation/ (run tools/checkpoint/evidence_jpeg.py): %s" % (len(big_png), ", ".join(big_png[:3])))

    with zipfile.ZipFile(zpath) as z:
        bad = z.testzip()
        names = set(n[len(PREFIX):] for n in z.namelist())
    report.append("Zip CRC test: %s" % ("OK" if bad is None else "FAILED at " + bad))
    ok &= bad is None
    report.append("Entries match collected files: %s" % ("OK" if names == set(files) else "MISMATCH"))
    ok &= names == set(files)
    missing = [r for r in REQUIRED if r not in names]
    report.append("Required files: %s" % ("OK" if not missing else "MISSING " + ", ".join(missing)))
    ok &= not missing
    report.append("Manifest checkpoint number matches: %s" % ("OK" if manifest_ok else "NO (update CHECKPOINT_MANIFEST.md)"))
    ok &= manifest_ok or a.staging

    tmp = tempfile.mkdtemp(prefix="eft_ckpt_")
    try:
        with zipfile.ZipFile(zpath) as z:
            z.extractall(tmp)
        proj = os.path.join(tmp, PREFIX.rstrip("/"))
        n_extracted = sum(len(fs) for _, _, fs in os.walk(proj))
        report.append("Extraction: %s (%d files)" % ("OK" if n_extracted == len(files) else "COUNT MISMATCH", n_extracted))
        ok &= n_extracted == len(files)
        if a.godot:
            code1, _ = run([a.godot, "--headless", "--editor", "--path", proj, "--quit-after", "3000"], proj, 900)
            code2, out2 = run([a.godot, "--headless", "--editor", "--path", proj, "--quit-after", "300"], proj, 900)
            ign = re.compile(r'Resources still in use at exit|RID allocations of type .* were leaked at exit|Pages in use exist at exit in PagedAllocator|ObjectDB instances leaked|mesh_get_surface_count|Parameter "m" is null|Custom cursor shape not supported|Blend file import is enabled|at: ')  # same as tools/qa/run_checks.sh
            import_errs = [l for l in out2.splitlines() if "ERROR" in l and not ign.search(l)]
            report.append("Headless import of extracted copy: %s" % ("OK" if not import_errs else "%d errors" % len(import_errs)))
            ok &= not import_errs
            code3, out3 = run([a.godot, "--headless", "--path", proj, "res://tools/qa/check_project.tscn"], proj, 900)
            line = next((l for l in out3.splitlines() if l.startswith("CHECK ")), "no CHECK line")
            report.append("Project check of extracted copy: %s" % line)
            ok &= "CHECK OK" in out3
        else:
            report.append("Godot verification: SKIPPED (no --godot given)")
    finally:
        if a.keep_extract:
            report.append("Extracted copy kept at: %s" % tmp)
        else:
            shutil.rmtree(tmp, ignore_errors=True)

    report.append("Time: %.0f s" % (time.time() - t0))
    report.append("RESULT: %s" % ("VERIFIED" if ok else "FAILED"))
    text = "\n".join(report)
    print(text)
    with open(zpath + ".verify.txt", "w") as fh:
        fh.write(text + "\n")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
