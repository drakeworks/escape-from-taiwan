# Voice script

Every spoken line in Escape from Taiwan is listed here, with who says it, how, and its state (WP-142, WP-143, D-107).
The CSV files open in Excel, Numbers or Google Sheets; save them as CSV (UTF-8).
A readable version of the whole script is generated at `documentation/design/VOICE_SCRIPT.md`.

| File | What it is |
|---|---|
| `voice_lines.csv` | **The script.** One row per spoken line. |
| `voice_cast.csv` | One row per character: voice, speed, pitch and filter. |
| `voice_pronunciations.csv` | How names are read. English voices get a respelling (Zhen → "Jen"); Chinese voices say the name in Chinese (Zhen → 振). |
| `voice_manifest.json` | Written by the generator: each line's file, length, a hash of what was spoken, and its recognition score. Don't edit. |
| `lines/<character>/<id>.ogg` | The audio, one file per line. |

## The script's columns (`voice_lines.csv`)

| Column | Meaning |
|---|---|
| `id` | Stable line id: `<scene>.<line>`, lowercase. Dialogue lines are `<dialogue id>.<node id>` (`survivor_intro.start`), and the dialogue box plays them automatically. Scenes follow the story: `a1_prologue`, `a2_market`, `phone_mum`, `radio`, `bark_zhen` and so on. |
| `character` | A `character` from `voice_cast.csv`. A character heard through a phone or radio and also in person has two cast rows with the same voice (`dr_lin`, `dr_lin_room`). |
| `language` | `en`, `zh` (Mandarin), `nan` (Taiwanese Hokkien) or `mixed`. |
| `text` | What is said, shown as the subtitle. For dialogue it must match the line in the game (a test checks this). Chinese in traditional characters. |
| `tts_text` | Optional: what the voice reads instead of `text` (a respelling, or Mandarin standing in for Hokkien). |
| `subtitle_en` | The English subtitle of any line with Chinese in it (required). |
| `subtitle_zh` | Optional Chinese subtitle. |
| `status` | `placeholder` (generated voice), `recorded` (a real recording, never overwritten), `final`, or `cut` (kept for the record, not played). |
| `source` | Where the line is used, or the story beat. |
| `wp` | The work package that will play it. |
| `notes` | Direction for the actor: mood, volume, context. |

## The cast (`voice_cast.csv`)

- `subtitle_name` is the name shown with the character's subtitles ("Zhen", "Mom").
- `voice` is either a Chinese voice `v11_<id>` (Kokoro v1.1-zh: 3-57 female, 58-102 male) or an English voice by name (`af_aoede`, `bf_emma`).
  - Chinese voices read Mandarin and English, so a Taiwanese character keeps one voice in every language.
  - Only Maya (Filipina) and the English emergency broadcast use English voices.
- `speed` is 1.0 for normal, lower for slower.
- `pitch` is in semitones; a small shift helps two characters who share a similar voice sound apart.
- `filter`: `none`, `radio`, `phone`, `loudhailer`, `pa` (public address) or `dream`.

Change a character's voice here and run `--force`: every line of theirs is regenerated.

## Making the audio

```
python3 tools/voice/generate_voice.py            # makes only the lines that changed
python3 tools/voice/generate_voice.py --verify   # ...and checks each new line with speech recognition
python3 tools/voice/generate_voice.py --check    # lists missing, out-of-date and poorly recognised lines
python3 tools/voice/generate_voice.py --only a1_prologue.03
python3 tools/voice/generate_voice.py --force    # remakes every placeholder (after changing the cast)
python3 tools/voice/generate_voice.py --script-md documentation/design/VOICE_SCRIPT.md
```

Then reimport in Godot: open the editor, or run `bash tools/build/import_project.sh`.

**Voices and setup:** placeholder voices are Kokoro v1.0 and v1.1-zh (Apache-2.0) through sherpa-onnx, offline. Setup is in the header of `tools/voice/generate_voice.py`.

**Words the voice can't read:** the model silently skips words missing from its lexicon. The generator handles most of them itself:
- it makes plurals and possessives ("engines", "Kao's");
- it splits compounds ("painkillers");
- it reads numbers and spells out short acronyms ("MRT").

Otherwise it stops on the line. Add the word to `voice_pronunciations.csv`, or give the line a `tts_text`.

**Recognition check (`--verify`):** a speech recogniser (SenseVoice) transcribes each new line, and the score (0-1) goes in the manifest. Below 0.6, `--check` lists the line. Listen to it and respell, or rephrase.

**Replacing a placeholder with a recording:**
1. Save the recording as `lines/<character>/<id>.ogg`.
2. Set the line's status to `recorded`.
3. Run `--adopt`.

**Taiwanese Hokkien (`nan`):** there is no Hokkien voice yet. These lines carry a Mandarin `tts_text`, and their notes say they need a Hokkien speaker. BreezyVoice 26 is the planned upgrade.

**`test_eft_voice_lines` fails when:**
- a dialogue line is missing from the script, or its text differs;
- a line has no audio, or its audio is out of date.
