#!/bin/bash
# The test menu's chapters (WP-233): plays the whole story with the bots (campaign.sh, about 50 minutes) and packs the save each mission began with into
# game/debug/chapters.zip (<mission>/player.res and <mission>/<Scene>.res). Run it again when a save's meaning changes or a mission is new.
#   tools/qa/bots/make_chapters.sh [out dir]      CHAPTERS_FROM=<data folder> packs the saves of a run that is there already
cd "$(dirname "$0")/../../.."
D=${CHAPTERS_FROM:-${BOT_DATA:-/tmp/eft_chapters}}
[ -n "$CHAPTERS_FROM" ] || BOT_DATA=$D bash tools/qa/bots/campaign.sh "${1:-/tmp/eft_chapters_out}" || echo "(the bots reported something: look at their logs)"
python3 - "$D" <<'P'
import glob, os, re, sys, zipfile
P = [f for f in glob.glob(sys.argv[1] + "/**/COGITO_player_state_bot_at_*.res", recursive=True)]
assert P, "no saves of the bots in " + sys.argv[1]
base = os.path.dirname(P[0]); ids = sorted(re.search(r"bot_at_(.+)\.res$", f).group(1) for f in P); n = 0
with zipfile.ZipFile("game/debug/chapters.zip", "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    def add(src, name): i = zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0)); i.compress_type = zipfile.ZIP_DEFLATED; z.writestr(i, open(src, "rb").read())
    for i in ids:
        src = i
        if i == "act3" and "a3_crossing" not in ids: i = "a3_crossing"      # (Act 3 begins with it under way: the save between the acts is its beginning)
        if not re.match(r"(a[1-4]_|supply_run$|t101_)", i): continue
        add(f"{base}/COGITO_player_state_bot_at_{src}.res", f"{i}/player.res"); n += 1
        for f in sorted(glob.glob(f"{base}/COGITO_scene_state_bot_at_{src}_*.res")):
            s = os.path.basename(f)[len(f"COGITO_scene_state_bot_at_{src}_"):]
            if re.match(r"[A-Z][A-Za-z0-9]*\.res$", s): add(f, f"{i}/{s}")
print(n, "chapters,", os.path.getsize("game/debug/chapters.zip") // 1024, "KB:", " ".join(ids))
P
