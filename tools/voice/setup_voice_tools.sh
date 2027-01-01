#!/bin/bash
# Sets up everything tools/voice/generate_voice.py needs to (re)generate the voice lines, on a fresh Linux
# machine or a Mac. Only needed to add or change spoken lines: the voiced .ogg files are already in the project.
#
#   tools/voice/setup_voice_tools.sh            # install the packages, download and unpack the models
#   tools/voice/setup_voice_tools.sh --check    # only report what is present
#
# What it sets up (about 870 MB downloaded, about 1 GB unpacked):
#   - Python packages: sherpa-onnx (the speech engine; 2.0.4 was used), soundfile, opencc-python-reimplemented,
#     numpy. pip needs --break-system-packages on some systems: the script retries with it.
#   - ffmpeg with the rubberband filter (pitch and tempo per character): from apt on Debian/Ubuntu.
#   - Three models from the sherpa-onnx releases on GitHub, unpacked into $EFT_TTS_HOME (default ~/tts), which
#     is where generate_voice.py looks:
#       kokoro-multi-lang-v1_0            the voices (English and most lines)          ~350 MB
#       kokoro-multi-lang-v1_1            the Mandarin voices                           ~365 MB
#       sherpa-onnx-sense-voice-zh-en-... speech recognition, for --verify only        ~166 MB
# On a Mac nothing of the system's is replaced: the Python packages go into $EFT_TTS_HOME/venv, an ffmpeg of its own
# into $EFT_TTS_HOME/ffmpeg (Homebrew's has no rubberband; its ffmpeg-full would upgrade other programs), Rhubarb for
# the lips into $EFT_TTS_HOME/rhubarb. Needs Homebrew (adds rubberband and libvorbis) and Apple's command line tools.
# In every new terminal there, first:   . ~/tts/env.sh
# Afterwards: python3 tools/voice/generate_voice.py --check   (from the project root)
# Licences: Kokoro (Apache 2.0), SenseVoice (its model licence on the release page), sherpa-onnx (Apache 2.0);
# see the README or LICENSE in each unpacked model folder. The voice script itself: game/audio/voice/voice_lines.csv
# (readable: documentation/design/VOICE_SCRIPT.md).
set -u
HOME_DIR="${EFT_TTS_HOME:-$HOME/tts}"
BASE="https://github.com/k2-fsa/sherpa-onnx/releases/download"
MODELS=(
  "tts-models/kokoro-multi-lang-v1_0.tar.bz2|kokoro-multi-lang-v1_0|model.onnx"
  "tts-models/kokoro-multi-lang-v1_1.tar.bz2|kokoro-multi-lang-v1_1|model.onnx"
  "asr-models/sherpa-onnx-sense-voice-zh-en-ja-ko-yue-int8-2025-09-09.tar.bz2|sherpa-onnx-sense-voice-zh-en-ja-ko-yue-int8-2025-09-09|model.int8.onnx"
)
FFMPEG_VERSION=7.1.1
RHUBARB_VERSION=1.14.0
MAC=0; [ "$(uname)" = Darwin ] && MAC=1
CHECK_ONLY=0
[ "${1:-}" = "--check" ] && CHECK_ONLY=1
missing=0

if [ $MAC = 1 ]; then
  if [ $CHECK_ONLY = 0 ]; then
    mkdir -p "$HOME_DIR"
    if [ ! -x "$HOME_DIR/venv/bin/python3" ]; then
      py=""; for v in 3.13 3.12 3.11 3.10; do command -v python$v >/dev/null && { py=python$v; break; }; done
      "${py:-python3}" -m venv "$HOME_DIR/venv" || exit 1
    fi
    cat > "$HOME_DIR/env.sh" <<EOF
# Written by tools/voice/setup_voice_tools.sh: the voice tools first on the PATH, for this terminal only.
export EFT_TTS_HOME="$HOME_DIR"
export PATH="$HOME_DIR/venv/bin:$HOME_DIR/ffmpeg/bin:$HOME_DIR/rhubarb:\$PATH"
EOF
  fi
  [ -f "$HOME_DIR/env.sh" ] && . "$HOME_DIR/env.sh"
fi

echo "== Python packages"
for mod in sherpa_onnx soundfile opencc numpy; do
  if python3 -c "import $mod" 2>/dev/null; then echo "  ok   $mod"; else echo "  MISSING $mod"; missing=1; fi
done
if [ $missing = 1 ] && [ $CHECK_ONLY = 0 ]; then
  pip install sherpa-onnx==2.0.4 soundfile opencc-python-reimplemented numpy \
    || pip install --break-system-packages sherpa-onnx==2.0.4 soundfile opencc-python-reimplemented numpy \
    || { echo "pip failed: install those four packages by hand"; exit 1; }
fi

echo "== ffmpeg with rubberband"
if command -v ffmpeg >/dev/null && ffmpeg -hide_banner -filters 2>/dev/null | grep -q rubberband; then
  echo "  ok   $(ffmpeg -version | head -1)"
elif [ $CHECK_ONLY = 0 ] && [ $MAC = 1 ]; then
  command -v brew >/dev/null || { echo "needs Homebrew (brew.sh)"; exit 1; }
  echo "  building ffmpeg $FFMPEG_VERSION into $HOME_DIR/ffmpeg (a few minutes)"
  HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_UPGRADE=1 HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1 brew install -q rubberband libvorbis || exit 1
  src="$(mktemp -d)"; pre="$(brew --prefix)"
  (cd "$src" && curl -fsSL "https://ffmpeg.org/releases/ffmpeg-$FFMPEG_VERSION.tar.xz" | tar xJ && cd "ffmpeg-$FFMPEG_VERSION" \
    && PKG_CONFIG_PATH="$pre/lib/pkgconfig" ./configure --prefix="$HOME_DIR/ffmpeg" --enable-gpl --enable-librubberband --enable-libvorbis \
       --disable-doc --disable-ffplay --disable-autodetect --extra-cflags="-I$pre/include" --extra-ldflags="-L$pre/lib" \
    && nice make -j4 && make install) > "$HOME_DIR/ffmpeg_build.log" 2>&1 || { echo "ffmpeg did not build: $HOME_DIR/ffmpeg_build.log"; exit 1; }
  rm -rf "$src"
  ffmpeg -hide_banner -filters 2>/dev/null | grep -q rubberband || { echo "ffmpeg has no rubberband filter"; exit 1; }
  echo "  ok   $(ffmpeg -version | head -1)"
elif [ $CHECK_ONLY = 0 ] && command -v apt-get >/dev/null; then
  (apt-get update -qq && apt-get install -y -qq ffmpeg) || sudo apt-get install -y ffmpeg \
    || { echo "could not install ffmpeg: install it (with librubberband) by hand"; exit 1; }
  ffmpeg -hide_banner -filters 2>/dev/null | grep -q rubberband || { echo "ffmpeg has no rubberband filter"; exit 1; }
else
  echo "  MISSING ffmpeg (with the rubberband filter)"; missing=1
fi

echo "== Models in $HOME_DIR"
mkdir -p "$HOME_DIR"
for m in "${MODELS[@]}"; do
  IFS="|" read -r path dir key <<< "$m"
  if [ -f "$HOME_DIR/$dir/$key" ]; then echo "  ok   $dir"; continue; fi
  if [ $CHECK_ONLY = 1 ]; then echo "  MISSING $dir"; missing=1; continue; fi
  echo "  downloading $path"
  tmp="$HOME_DIR/$(basename "$path")"
  curl -fL --retry 3 -o "$tmp" "$BASE/$path" || { echo "download failed: $BASE/$path"; exit 1; }
  tar -xjf "$tmp" -C "$HOME_DIR" && rm -f "$tmp"
  [ -f "$HOME_DIR/$dir/$key" ] && echo "  ok   $dir" || { echo "unpacked, but $dir/$key is missing"; exit 1; }
done

if [ $MAC = 1 ]; then
  echo "== Rhubarb (lips)"
  if command -v rhubarb >/dev/null; then echo "  ok   $(rhubarb --version | grep -i version)"
  elif [ $CHECK_ONLY = 1 ]; then echo "  MISSING rhubarb"; missing=1
  else
    r="Rhubarb-Lip-Sync-$RHUBARB_VERSION-macOS"; tmp="$(mktemp -d)"
    curl -fsSL --retry 3 -o "$tmp/r.zip" "https://github.com/DanielSWolf/rhubarb-lip-sync/releases/download/v$RHUBARB_VERSION/$r.zip" \
      && unzip -q "$tmp/r.zip" -d "$tmp" && mv "$tmp/$r" "$HOME_DIR/rhubarb" || { echo "rhubarb: download failed"; exit 1; }
    rm -rf "$tmp"; echo "  ok   rhubarb $RHUBARB_VERSION"
  fi
fi

if [ $CHECK_ONLY = 1 ] && [ $missing = 1 ]; then
  echo "Something is missing: run tools/voice/setup_voice_tools.sh without --check."
  exit 1
fi
[ $MAC = 1 ] && echo "First, in every new terminal: . $HOME_DIR/env.sh"
echo "Ready. From the project root: python3 tools/voice/generate_voice.py --check"
