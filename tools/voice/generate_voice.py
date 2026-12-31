#!/usr/bin/env python3
"""Voice lines from the voice script (WP-142/WP-143, D-107).

Reads game/audio/voice/voice_lines.csv (the script: one row per spoken line) and voice_cast.csv (one row
per character: voice, speed, pitch, filter) and makes one .ogg per line in game/audio/voice/lines/<character>/.
game/audio/voice/voice_manifest.json records each line's file, length, a hash of what was spoken and how,
and (with --verify) how well a speech recogniser understood it. Only changed lines are regenerated.

Placeholder voices, all offline, Apache-2.0, through sherpa-onnx:
  - Chinese voices "v11_<id>" (Kokoro v1.1-zh: 3-57 female, 58-102 male). They read Mandarin and English,
    so one voice covers a character's English, Chinese and mixed lines.
  - English voices by name ("af_aoede", "bf_emma": Kokoro v1.0) for characters who aren't Taiwanese.
Lines whose status is "recorded" or "final" are never overwritten (put the file in place, run --adopt).

Usage:
  python3 tools/voice/generate_voice.py            # generate what changed
  python3 tools/voice/generate_voice.py --check    # exit 1 if any line is missing or out of date
  python3 tools/voice/generate_voice.py --verify   # also run speech recognition on new lines (score 0-1)
  python3 tools/voice/generate_voice.py --only ID  # (re)generate one line
  python3 tools/voice/generate_voice.py --force    # regenerate every placeholder
  python3 tools/voice/generate_voice.py --adopt    # record hashes of recorded/final files as they are
  python3 tools/voice/generate_voice.py --script-md documentation/design/VOICE_SCRIPT.md   # readable script

Setup (once): tools/voice/setup_voice_tools.sh does all of this (packages, ffmpeg, the three models).
By hand: pip install sherpa-onnx soundfile opencc-python-reimplemented numpy; ffmpeg (with rubberband)
on PATH; unpack from https://github.com/k2-fsa/sherpa-onnx/releases/download/:
  tts-models/kokoro-multi-lang-v1_0.tar.bz2  -> EFT_TTS_MODEL     (default ~/tts/kokoro-multi-lang-v1_0)
  tts-models/kokoro-multi-lang-v1_1.tar.bz2  -> EFT_TTS_MODEL_ZH  (default ~/tts/kokoro-multi-lang-v1_1)
  asr-models/sherpa-onnx-sense-voice-zh-en-ja-ko-yue-int8-2025-09-09.tar.bz2 -> EFT_ASR_MODEL (--verify only)
"""
import argparse, csv, difflib, glob, hashlib, json, os, re, subprocess, sys, tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
VOICE_DIR = os.path.join(ROOT, "game", "audio", "voice")
LINES_CSV = os.path.join(VOICE_DIR, "voice_lines.csv")
CAST_CSV = os.path.join(VOICE_DIR, "voice_cast.csv")
PRONOUNCE_CSV = os.path.join(VOICE_DIR, "voice_pronunciations.csv")
MANIFEST = os.path.join(VOICE_DIR, "voice_manifest.json")
RES_PREFIX = "res://game/audio/voice/lines/"
HOMES = [h for h in [os.environ.get("EFT_TTS_HOME", ""), os.path.expanduser("~/tts"), "/home/claude/tts"] if h]   # EFT_TTS_HOME: tools/voice/setup_voice_tools.sh

# Kokoro multi-lang v1.0 speaker ids (sherpa-onnx docs).
KOKORO10 = ("af_alloy af_aoede af_bella af_heart af_jessica af_kore af_nicole af_nova af_river af_sarah af_sky "
            "am_adam am_echo am_eric am_fenrir am_liam am_michael am_onyx am_puck am_santa bf_alice bf_emma "
            "bf_isabella bf_lily bm_daniel bm_fable bm_george bm_lewis ef_dora em_alex ff_siwis hf_alpha hf_beta "
            "hm_omega hm_psi if_sara im_nicola jf_alpha jf_gongitsune jf_nezumi jf_tebukuro jm_kumo pf_dora "
            "pm_alex pm_santa zf_xiaobei zf_xiaoni zf_xiaoxiao zf_xiaoyi zm_yunjian zm_yunxi zm_yunxia zm_yunyang").split()
SID10 = {n: i for i, n in enumerate(KOKORO10)}

FILTERS = {
    "none": "",
    "radio": "highpass=f=350,lowpass=f=3200,acompressor=threshold=0.1:ratio=6,volume=1.6,asoftclip=type=tanh",
    "phone": "highpass=f=300,lowpass=f=3400,acompressor=threshold=0.15:ratio=4,volume=1.3",
    "loudhailer": "highpass=f=500,lowpass=f=4000,volume=2.2,asoftclip=type=tanh,aecho=0.8:0.6:90:0.25",
    "pa": "highpass=f=250,lowpass=f=5000,aecho=0.8:0.7:120|260:0.3|0.2",
    "door": "lowpass=f=1100,volume=1.5,aecho=0.8:0.6:35:0.3",
    "dream": "aecho=0.8:0.85:60|140:0.35|0.25,lowpass=f=6000",
}
STATUSES = {"placeholder", "recorded", "final", "cut"}
LANGS = {"en", "zh", "nan", "mixed"}
ID_RE = re.compile(r"^[a-z0-9_]+(\.[a-z0-9_]+)+$")
CJK = re.compile(r"[㐀-鿿]")


def read_csv(path):
    with open(path, newline="", encoding="utf-8-sig") as f:
        return list(csv.DictReader(f))


def write_csv(path, rows, fields):
    with open(path, "w", newline="", encoding="utf-8-sig") as f:
        w = csv.DictWriter(f, fieldnames=fields, lineterminator="\n")
        w.writeheader()
        w.writerows(rows)


def is_chinese_voice(voice):
    return voice.startswith("v11_") or voice.startswith("z")


def voice_ok(voice):
    if voice.startswith("v11_"):
        return voice[4:].isdigit() and 3 <= int(voice[4:]) <= 102
    return voice in SID10


def line_speed(line, cast):
    """WP-171 (D-243): a line's own speed (voice_lines.csv column speed), else its character's."""
    return (line.get("speed") or "").strip() or cast[line["character"]]["speed"]


def line_hash(line, cast):
    """Same string as VoiceLibrary.line_hash() in GDScript; change both together."""
    c = cast[line["character"]]
    spoken = line["tts_text"] or line["text"]
    return hashlib.md5("|".join([c["voice"], line_speed(line, cast), c["pitch"], c["filter"], spoken]).encode("utf-8")).hexdigest()


def speaker_name(cast, character):
    """The name shown with a subtitle (voice_cast.csv subtitle_name)."""
    return cast[character].get("subtitle_name") or character if character in cast else character


def rel_file(line):
    return "%s/%s.ogg" % (line["character"], line["id"])


def validate(lines, cast):
    errors, seen = [], set()
    for c in cast.values():
        if not voice_ok(c["voice"]):
            errors.append("cast %s: unknown voice %s" % (c["character"], c["voice"]))
        if c["filter"] not in FILTERS:
            errors.append("cast %s: unknown filter %s" % (c["character"], c["filter"]))
        try:
            float(c["speed"]); float(c["pitch"] or 0)
        except ValueError:
            errors.append("cast %s: speed and pitch must be numbers" % c["character"])
    for l in lines:
        i = l["id"]
        if not ID_RE.match(i):
            errors.append("%s: id must be lowercase words joined by dots (dialogue.node)" % i)
        if i in seen:
            errors.append("%s: duplicate id" % i)
        seen.add(i)
        if l["character"] not in cast:
            errors.append("%s: character %s is not in voice_cast.csv" % (i, l["character"]))
        elif not is_chinese_voice(cast[l["character"]]["voice"]) and CJK.search(l["tts_text"] or l["text"]):
            errors.append("%s: %s has an English voice but the line has Chinese" % (i, l["character"]))
        if l["status"] not in STATUSES:
            errors.append("%s: status %s (use %s)" % (i, l["status"], ", ".join(sorted(STATUSES))))
        if l["language"] not in LANGS:
            errors.append("%s: language %s (use %s)" % (i, l["language"], ", ".join(sorted(LANGS))))
        if not l["text"].strip():
            errors.append("%s: empty text" % i)
        sp = (l.get("speed") or "").strip()
        if sp:
            try:
                if not 0.6 <= float(sp) <= 1.6:
                    errors.append("%s: speed %s (0.6 to 1.6, or blank for the character's)" % (i, sp))
            except ValueError:
                errors.append("%s: speed must be a number or blank" % i)
        if CJK.search(l["text"]) and l["language"] != "en" and not l.get("subtitle_en", "").strip():
            errors.append("%s: Chinese line without subtitle_en" % i)
    return errors


def model_dir(env, name):
    d = os.environ.get(env) or next((os.path.join(h, name) for h in HOMES if os.path.isdir(os.path.join(h, name))), None)
    if not d or not os.path.isfile(os.path.join(d, "model.onnx")):
        sys.exit("%s not found: set %s (see the header of this script)." % (name, env))
    return d


class Tts:
    def __init__(self):
        from opencc import OpenCC
        self.models = {}
        self.t2s = OpenCC("t2s")   # the Kokoro lexicon is simplified Chinese; the script stays traditional
        d = model_dir("EFT_TTS_MODEL_ZH", "kokoro-multi-lang-v1_1")
        self.lex = {}
        with open(os.path.join(d, "lexicon-us-en.txt"), encoding="utf-8") as f:
            for ln in f:
                w, _, ph = ln.rstrip("\n").partition(" ")
                if w and ph:
                    self.lex.setdefault(w.lower(), ph)
        self.en = set(self.lex)
        self.extra = {}   # derived entries (plurals, possessives), written to an extra lexicon file
        self.extra_path = os.path.join(tempfile.gettempdir(), "eft_voice_extra_lexicon.txt")
        self.say_as = {"en": {}, "zh": {}}
        if os.path.isfile(PRONOUNCE_CSV):
            for r in read_csv(PRONOUNCE_CSV):
                self.say_as["en"][r["word"].lower()] = r["say_as_en"]
                self.say_as["zh"][r["word"].lower()] = r["say_as_zh"] or r["say_as_en"]
        self.used = {}

    def _model(self, key):
        if key not in self.models:
            import sherpa_onnx
            d = model_dir("EFT_TTS_MODEL_ZH", "kokoro-multi-lang-v1_1") if key == "v11" else model_dir("EFT_TTS_MODEL", "kokoro-multi-lang-v1_0")
            j = lambda n: os.path.join(d, n)
            cfg = sherpa_onnx.OfflineTtsConfig(
                model=sherpa_onnx.OfflineTtsModelConfig(
                    kokoro=sherpa_onnx.OfflineTtsKokoroModelConfig(
                        model=j("model.onnx"), voices=j("voices.bin"), tokens=j("tokens.txt"),
                        data_dir=j("espeak-ng-data"), dict_dir=j("dict"),
                        lexicon=",".join([j("lexicon-us-en.txt"), j("lexicon-zh.txt")] + ([self.write_extra()] if self.extra else []))),
                    num_threads=max(1, os.cpu_count() or 1)),
                rule_fsts=",".join(j(n) for n in ["date-zh.fst", "phone-zh.fst", "number-zh.fst"]),
                max_num_sentences=1)
            self.models[key] = sherpa_onnx.OfflineTts(cfg)
        return self.models[key]

    def prepare(self, text, chinese_voice):
        """The text the voice will read: respellings from voice_pronunciations.csv (Chinese voices read
        names in Chinese, "Zhen" as 振), then English words the lexicon knows: a possessive ("mother's" ->
        "mothers") or a compound split ("painkillers" -> "pain killers"). Returns (text, unresolved words)."""
        table = self.say_as["zh" if chinese_voice else "en"]
        self.used = {}
        for word, say in sorted(table.items(), key=lambda kv: -len(kv[0])):   # longest first ("zhen-wen")
            # the word, or its possessive ("Kao's"): Chinese voices drop the 's, English voices keep it
            pat = r"(?<![A-Za-z0-9'])" + re.escape(word) + r"('s)?(?![A-Za-z0-9'])"
            if re.search(pat, text, flags=re.I):
                self.used[word] = say
                text = re.sub(pat, lambda m: say + (m.group(1) or "" if not CJK.search(say) else ""), text, flags=re.I)
        unresolved = []

        def fix(m):
            w = m.group(0)
            lw = w.lower()
            if lw in self.en or lw in self.extra:
                return w
            if lw.isdigit():
                from num2words import num2words
                return " " + num2words(int(lw)).replace("-", " ").replace(",", "") + " "
            ph = self.derive(lw)
            if ph:
                self.extra[lw] = ph
                return w
            if w.isupper() and len(w) <= 4 and all(c.lower() in self.en for c in w):
                return " ".join(w)   # an acronym: MRT -> M R T
            for k in range(len(lw) - 3, 2, -1):
                if lw[:k] in self.en and lw[k:] in self.en:
                    return w[:k] + " " + w[k:]
            unresolved.append(w)
            return w

        return re.sub(r"[A-Za-z][A-Za-z']*|[0-9]+", fix, text), unresolved

    def derive(self, w):
        """Phonemes for an inflected form the lexicon lacks (it has "engine" but not "engines"):
        plurals, third person -s, possessives, the past in -ed."""
        def plus_s(ph):
            last = ph.split()[-1]
            if last in ("s", "z", "ʃ", "ʒ", "ʧ", "ʤ"):
                return ph + " ᵻ z"
            return ph + (" s" if last in ("p", "t", "k", "f", "θ") else " z")
        if w.endswith("s'") and w[:-2] in self.lex:
            return plus_s(self.lex[w[:-2]])
        if w.endswith("'s") and w[:-2] in self.lex:
            return plus_s(self.lex[w[:-2]])
        if w.endswith("ies") and w[:-3] + "y" in self.lex:
            return self.lex[w[:-3] + "y"] + " z"
        if w.endswith("es") and w[:-2] in self.lex and re.search(r"(s|x|z|ch|sh)$", w[:-2]):
            return plus_s(self.lex[w[:-2]])
        if w.endswith("s") and w[:-1] in self.lex:
            return plus_s(self.lex[w[:-1]])
        if w.endswith("ed"):   # washed, waited, remembered
            base = self.lex.get(w[:-2]) or self.lex.get(w[:-1])
            if base:
                last = base.split()[-1]
                return base + (" ᵻ d" if last in ("t", "d") else " t" if last in ("p", "k", "f", "θ", "s", "ʃ", "ʧ") else " d")
        return None

    def write_extra(self):
        with open(self.extra_path, "w", encoding="utf-8") as f:
            for w, ph in sorted(self.extra.items()):
                f.write("%s %s\n" % (w, ph))
        return self.extra_path

    def say(self, text, voice, speed, wav_path):
        """Speaks [text]; returns (text read, words the model could not read). The model drops words it
        cannot read, so they are caught here: from the lexicon check, or from its own stderr messages."""
        import soundfile as sf
        chinese = is_chinese_voice(voice)
        text, unresolved = self.prepare(text, chinese)
        if unresolved:
            return text, unresolved
        if voice.startswith("v11_"):
            tts, sid = self._model("v11"), int(voice[4:])
        else:
            tts, sid = self._model("v10"), SID10[voice]
        with tempfile.TemporaryFile(mode="w+b") as err:
            sys.stderr.flush()
            saved = os.dup(2)
            os.dup2(err.fileno(), 2)
            try:
                a = tts.generate(self.t2s.convert(text), sid=sid, speed=speed)
            finally:
                os.dup2(saved, 2)
                os.close(saved)
            err.seek(0)
            skipped = re.findall(r"OOV word skipped: '([^']*)'", err.read().decode("utf-8", "replace"))
        if skipped:
            return text, skipped
        sf.write(wav_path, a.samples, a.sample_rate)
        return text, []


class Asr:
    """Speech recognition to check a generated line says what it should (SenseVoice: zh, en)."""
    def __init__(self):
        import sherpa_onnx
        from opencc import OpenCC
        d = os.environ.get("EFT_ASR_MODEL") or next(iter(sorted(
            p for h in HOMES for p in glob.glob(os.path.join(h, "sherpa-onnx-sense-voice-*")))), None)
        if not d:
            sys.exit("SenseVoice model not found: set EFT_ASR_MODEL (see the header of this script).")
        self.rec = sherpa_onnx.OfflineRecognizer.from_sense_voice(
            model=os.path.join(d, "model.int8.onnx"), tokens=os.path.join(d, "tokens.txt"), use_itn=True,
            num_threads=max(1, os.cpu_count() or 1))
        self.t2s = OpenCC("t2s")

    def norm(self, s):
        s = self.t2s.convert(s).lower()
        return re.sub(r"[^\w㐀-鿿]|_", "", s)

    def score(self, wav, expected):
        import soundfile as sf
        a, sr = sf.read(wav, dtype="float32")
        if a.ndim > 1:
            a = a.mean(axis=1)
        st = self.rec.create_stream()
        with tempfile.TemporaryFile(mode="w+b") as err:   # it logs resampling on stderr
            saved = os.dup(2)
            os.dup2(err.fileno(), 2)
            try:
                st.accept_waveform(sr, a)
                self.rec.decode_stream(st)
            finally:
                os.dup2(saved, 2)
                os.close(saved)
        heard = st.result.text
        return round(difflib.SequenceMatcher(None, self.norm(expected), self.norm(heard)).ratio(), 2), heard


def encode(wav, ogg, flt, pitch):
    chain = []
    if pitch:
        chain.append("rubberband=pitch=%.4f" % (2 ** (pitch / 12.0)))
    chain.append("silenceremove=start_periods=1:start_threshold=-50dB,areverse,"
                 "silenceremove=start_periods=1:start_threshold=-50dB,areverse,loudnorm=I=-18:TP=-2:LRA=11")
    if FILTERS[flt]:
        chain.append(FILTERS[flt])
        # WP-188 (D-256): the filter changes the loudness; level again, 2 dB under the room voices
        # (tools/audio/loudness.py's targets: voice -18, voice_filtered -20 LUFS).
        chain.append("loudnorm=I=-20:TP=-2:LRA=11")
    os.makedirs(os.path.dirname(ogg), exist_ok=True)
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", wav, "-af", ",".join(chain), "-ar", "44100",
                    "-ac", "1", "-c:a", "libvorbis", "-q:a", "5", ogg], check=True)


def seconds(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path],
                         capture_output=True, text=True, check=True).stdout.strip()
    return round(float(out), 2)


def script_md(lines, cast, manifest, path):
    """A readable version of the script, grouped by scene (the id before its last dot)."""
    out = ["# Escape from Taiwan: voice script", "",
           "*Generated from `game/audio/voice/voice_lines.csv` by `tools/voice/generate_voice.py --script-md`. "
           "Edit the CSV, not this file.*", "",
           "| Character | Voice | Speed | Pitch | Filter | Who |", "|---|---|---|---|---|---|"]
    for c in cast.values():
        out.append("| %s | %s | %s | %s | %s | %s |" % (c["character"], c["voice"], c["speed"], c["pitch"] or "0", c["filter"], c["name"]))
    scene = None
    total = sum(m.get("seconds", 0) for m in manifest.values())
    out += ["", "%d lines, %.1f minutes of audio." % (len([l for l in lines if l["status"] != "cut"]), total / 60.0)]
    for l in lines:
        s = l["id"].rsplit(".", 1)[0]
        if s != scene:
            scene = s
            out += ["", "## %s" % s, ""]
            if l["source"] or l["wp"]:
                out += ["*%s%s*" % (l["source"], (" · " + l["wp"]) if l["wp"] else ""), ""]
        name = re.split(r" \(|,", cast[l["character"]]["name"])[0] if l["character"] in cast else l["character"]
        cut = " ~~(cut)~~" if l["status"] == "cut" else ""
        line = "**%s:** %s%s" % (name, l["text"], cut)
        if l.get("subtitle_en"):
            line += "  \n  *%s*" % l["subtitle_en"]
        if (l.get("speed") or "").strip() or (l["tts_text"] and l["tts_text"] != l["text"]):   # WP-171: the direction
            line += "  \n  [direction: %s%s]" % ("speed %s; " % l["speed"] if (l.get("speed") or "").strip() else "",
                                               "spoken as \"%s\"" % l["tts_text"] if l["tts_text"] else "the text as written")
        if l["notes"]:
            line += "  \n  (%s)" % l["notes"]
        out.append("- `%s` %s" % (l["id"].rsplit(".", 1)[1], line))
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print("wrote", path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--adopt", action="store_true")
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--only")
    ap.add_argument("--script-md")
    a = ap.parse_args()

    cast = {c["character"]: c for c in read_csv(CAST_CSV)}
    lines = read_csv(LINES_CSV)
    errors = validate(lines, cast)
    if errors:
        print("\n".join("ERROR " + e for e in errors))
        return 1
    manifest = json.load(open(MANIFEST, encoding="utf-8")) if os.path.isfile(MANIFEST) else {}
    if a.script_md:
        script_md(lines, cast, manifest, a.script_md)
        return 0
    live = [l for l in lines if l["status"] != "cut"]

    pron = read_csv(PRONOUNCE_CSV) if os.path.isfile(PRONOUNCE_CSV) else []
    say_as = {}
    for r in pron:
        say_as[r["word"].lower()] = (r["say_as_en"], r["say_as_zh"] or r["say_as_en"])
    stale = []
    for l in live:
        m = manifest.get(l["id"])
        f = os.path.join(VOICE_DIR, "lines", rel_file(l))
        zh = is_chinese_voice(cast[l["character"]]["voice"])
        if not m or not os.path.isfile(f) or m.get("hash") != line_hash(l, cast) or m.get("file") != RES_PREFIX + rel_file(l) \
                or any(say_as.get(w, (None, None))[1 if zh else 0] != v for w, v in m.get("say_as", {}).items()):
            stale.append(l)
    if a.check:
        for l in stale:
            print("STALE", l["id"])
        extra = sorted(set(manifest) - {l["id"] for l in live})
        for i in extra:
            print("ORPHAN", i)
        low = sorted(i for i, m in manifest.items() if m.get("asr_score", 1) < 0.6)
        for i in low:
            print("LOW ASR %s %.2f: heard %r" % (i, manifest[i]["asr_score"], manifest[i].get("asr_heard", "")))
        print("voice lines: %d, up to date: %d, low recognition: %d" % (len(live), len(live) - len(stale), len(low)))
        return 1 if stale or extra else 0

    todo = [l for l in live if (a.force and l["status"] == "placeholder") or l in stale]
    if a.only:
        todo = [l for l in live if l["id"] == a.only]
        if not todo:
            print("no live line", a.only)
            return 1
    tts = None
    asr = Asr() if a.verify else None
    failed = 0
    if any(l["status"] == "placeholder" for l in todo):
        tts = Tts()
        for l in todo:   # derived lexicon entries must exist before the models load
            tts.prepare(l["tts_text"] or l["text"], is_chinese_voice(cast[l["character"]]["voice"]))
    with tempfile.TemporaryDirectory() as tmp:
        for n, l in enumerate(todo):
            out = os.path.join(VOICE_DIR, "lines", rel_file(l))
            read = ""
            if l["status"] in ("recorded", "final"):
                if not a.adopt:
                    print("SKIP %s (%s: put the recording at %s and run --adopt)" % (l["id"], l["status"], out))
                    continue
                if not os.path.isfile(out):
                    print("MISSING recording", out)
                    continue
            else:
                tts = tts or Tts()
                c = cast[l["character"]]
                wav = os.path.join(tmp, "line.wav")
                read, skipped = tts.say(l["tts_text"] or l["text"], c["voice"], float(line_speed(l, cast)), wav)
                if skipped:
                    print("ERROR %s: the voice cannot read %s. Add them to voice_pronunciations.csv or give the line a tts_text."
                          % (l["id"], ", ".join(repr(w) for w in skipped)))
                    failed += 1
                    continue
                encode(wav, out, c["filter"], float(c["pitch"] or 0))
            entry = {"file": RES_PREFIX + rel_file(l), "character": l["character"],
                     "hash": line_hash(l, cast), "seconds": seconds(out), "status": l["status"]}
            if tts and l["status"] == "placeholder" and tts.used:
                entry["say_as"] = dict(sorted(tts.used.items()))
            if asr and l["status"] == "placeholder":
                score, heard = asr.score(os.path.join(tmp, "line.wav"), read)
                entry["asr_score"], entry["asr_heard"] = score, heard
            elif l["id"] in manifest and manifest[l["id"]].get("hash") == entry["hash"]:
                for k in ("asr_score", "asr_heard"):
                    if k in manifest[l["id"]]:
                        entry[k] = manifest[l["id"]][k]
            manifest[l["id"]] = entry
            print("OK %3d/%d %-30s %5.2fs%s" % (n + 1, len(todo), l["id"], entry["seconds"],
                  ("  asr %.2f" % entry["asr_score"]) if "asr_score" in entry else ""), flush=True)
            if n % 20 == 19:   # keep progress if a long run is stopped
                with open(MANIFEST, "w", encoding="utf-8") as fh:
                    json.dump(dict(sorted(manifest.items())), fh, ensure_ascii=False, indent=1)
    for l in live:   # what the game shows: speaker name and subtitle (kept current without regenerating)
        if l["id"] in manifest:
            manifest[l["id"]]["speaker"] = speaker_name(cast, l["character"])
            manifest[l["id"]]["subtitle"] = l.get("subtitle_en") or l["text"]
    for i in sorted(set(manifest) - {l["id"] for l in live}):
        f = os.path.join(ROOT, manifest[i]["file"].replace("res://", ""))
        if manifest[i].get("status") == "placeholder":
            for p in (f, f + ".import"):
                if os.path.isfile(p):
                    os.remove(p)
        del manifest[i]
        print("REMOVED", i)
    with open(MANIFEST, "w", encoding="utf-8") as fh:
        json.dump(dict(sorted(manifest.items())), fh, ensure_ascii=False, indent=1)
        fh.write("\n")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
