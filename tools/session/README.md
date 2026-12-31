# Session helpers

The small scripts an AI session on the Linux build machine used between checkpoints. Nothing in the game needs them; they save the next session from writing them again. They hold paths of that machine (`/home/claude/...`, `/tmp/...`): change those first.

- **Records of a checkpoint:** `add_wps265.py` (enters work packages), `mk265.py` (the texts, writes a spec), `cp_docs3.py <spec>` (writes the documents), `fixwp.py`, `python3 tools/wpgen/render.py documentation`, `hand265.py` (handover and state).
- **Importing:** `xi.sh`, `xi1.sh`, `impmain.sh`.
- **Tests:** `one19.sh`, `onem.sh` (one test), `lanes3.sh` (a list of tests, two at a time), `gdc219.sh` (parse check).
- **Pictures and films:** `shotw.sh`, `look.sh`, `basin.sh`, `lab.sh`, `bafilm.py`, `ba264.py`, `sheet.py`.
