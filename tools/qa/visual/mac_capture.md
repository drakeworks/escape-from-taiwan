# GPU capture on your Mac

Our test machine has no graphics card, so the game is drawn there by a slow software renderer. Some faults only
show on a real GPU (shadows, fog, reflections, frame rate). This script takes the same pictures on your Mac and
packs them into one zip for you to upload.

## What you need

- Godot 4.2.2 installed as an app, normally `/Applications/Godot.app`.
- The unzipped checkpoint folder (the one that contains `project.godot`).
- About 10 to 20 minutes, with the Mac plugged in. A Godot window opens and closes several times. Leave it alone
  while it works.

## Run it

1. Open **Terminal** (Applications > Utilities > Terminal).
2. Type `bash ` (with a space after it), drag the file `tools/qa/visual/mac_capture.sh` from the checkpoint folder
   into the Terminal window, and press Return. You end up running:

       bash /path/to/EscapeFromTaiwan/tools/qa/visual/mac_capture.sh

3. When it says `Done:`, there is a file called `eft_gpu_capture_<date>_<time>.zip` on your Desktop. Upload that file.

## If something goes wrong

- **"Godot not found"**: Godot is not in Applications. Run it like this instead, with the path to your Godot app:
  `GODOT=/path/to/Godot.app/Contents/MacOS/Godot bash /path/to/mac_capture.sh`
- **macOS says Godot "cannot be opened" or is from an unidentified developer**: open Godot once by right-clicking
  it in Finder and choosing Open, then run the script again.
- **"Some runs did not finish cleanly"**: upload the zip anyway. The logs inside it show what happened.
- **A small screen** (for example a 13-inch MacBook): macOS may shrink the 1920x1080 window. The script notes the
  real picture size in `machine.txt`. That is fine. You can also ask for a smaller size: add `--res 1600x900`.

## Extras (optional)

- `--with-clips` also records the camera-path clips (walks, drives, turns) at 30 frames a second. This adds
  about 10 more minutes.
- `--with-ui` also measures every menu at several window sizes.

## What is in the zip

- `look_sweep/`: the fixed views of every region (`look_sweep.jpg` is the contact sheet).
- `shot_grid/`: the grid of views, if this checkpoint has it.
- `turntable/`: every character, weapon and vehicle from 8 angles (`turntable_*.jpg`, `manifest.json`).
- `logs/`: what Godot printed, including the name of the GPU it used.
- `machine.txt`: the Mac's model, chip, GPU and macOS version. No personal files or names are included.
